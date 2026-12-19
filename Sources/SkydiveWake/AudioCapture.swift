import Foundation
import AVFoundation
import CoreAudio
import AudioToolbox
import WakeCore

struct MicrophoneOption: Identifiable,Hashable {let id:String;let name:String;let deviceID:AudioDeviceID}
func microphones()->[MicrophoneOption] {
    var address=AudioObjectPropertyAddress(mSelector:kAudioHardwarePropertyDevices,mScope:kAudioObjectPropertyScopeGlobal,mElement:kAudioObjectPropertyElementMain)
    var size:UInt32=0
    guard AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject),&address,0,nil,&size)==noErr else{return []}
    var devices=[AudioDeviceID](repeating:0,count:Int(size)/MemoryLayout<AudioDeviceID>.size)
    guard AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject),&address,0,nil,&size,&devices)==noErr else{return []}
    return devices.compactMap {device in
        var a=AudioObjectPropertyAddress(mSelector:kAudioDevicePropertyStreams,mScope:kAudioDevicePropertyScopeInput,mElement:kAudioObjectPropertyElementMain);var count:UInt32=0
        guard AudioObjectGetPropertyDataSize(device,&a,0,nil,&count)==noErr,count>0 else{return nil}
        func string(_ selector:AudioObjectPropertySelector)->String? {
            var a=AudioObjectPropertyAddress(mSelector:selector,mScope:kAudioObjectPropertyScopeGlobal,mElement:kAudioObjectPropertyElementMain)
            var value:CFString?;var n=UInt32(MemoryLayout<CFString?>.size)
            let status=withUnsafeMutablePointer(to:&value){AudioObjectGetPropertyData(device,&a,0,nil,&n,UnsafeMutableRawPointer($0))}
            guard status==noErr,let value else{return nil};return value as String
        }
        guard let uid=string(kAudioDevicePropertyDeviceUID),let name=string(kAudioObjectPropertyName) else{return nil}
        return MicrophoneOption(id:uid,name:name,deviceID:device)
    }
}
final class RecognitionWorker {
    let queue=DispatchQueue(label:"app.skydivewake.recognition",qos:.utility)
    private var engine:SpeechEngine?
    private var phrase=""
    private var matcher=WakeMatcher(phrase:"")
    private var sampleBuffer=[Float]()
    private let lock=NSLock()
    private var generation=0
    private var pending=0
    private var converter:AVAudioConverter?
    private var sourceRate:Double=0
    func invalidate(){lock.lock();generation+=1;lock.unlock()}
    private func valid(_ token:Int)->Bool {lock.lock();defer{lock.unlock()};return token==generation}
    func prepare(resources:ModelResources,phrase:String,completion:@escaping(Result<Int,Error>)->Void) {
        invalidate();lock.lock();let token=generation;lock.unlock()
        queue.async { [weak self] in
            guard let self,self.valid(token) else{return}
            do {
                // Recreate streams and VAD per session; one model at a time, no simultaneous decoders.
                self.engine=nil
                self.engine=try SpeechEngine(resources:resources,phrase:phrase)
                self.phrase=phrase;self.matcher=WakeMatcher(phrase:phrase);self.sampleBuffer=[];self.converter=nil
                DispatchQueue.main.async {if self.valid(token){completion(.success(token))}}
            }catch{DispatchQueue.main.async{if self.valid(token){completion(.failure(error))}}}
        }
    }
    func submit(_ input:AVAudioPCMBuffer,token:Int,event:@escaping(String,Int)->Void,failed:@escaping(String)->Void) {
        lock.lock()
        guard generation==token else{lock.unlock();return}
        guard pending<8 else{lock.unlock();DispatchQueue.main.async{failed("音频处理暂时跟不上，监听已停止。请关闭高负载程序后再开始。")};return}
        pending+=1;lock.unlock()
        guard let copy=AVAudioPCMBuffer(pcmFormat:input.format,frameCapacity:input.frameLength) else {lock.lock();pending-=1;lock.unlock();return}
        copy.frameLength=input.frameLength
        if let source=input.floatChannelData,let dest=copy.floatChannelData {
            for channel in 0..<Int(input.format.channelCount){memcpy(dest[channel],source[channel],Int(input.frameLength)*MemoryLayout<Float>.size)}
        }else{lock.lock();pending-=1;lock.unlock();DispatchQueue.main.async{failed("麦克风未提供浮点音频，请改用系统默认输入后重试。")};return}
        queue.async { [weak self] in
            guard let self else{return}
            defer{self.lock.lock();self.pending-=1;self.lock.unlock()}
            guard self.valid(token),let engine=self.engine else{return}
            do {
                guard let target=AVAudioFormat(commonFormat:.pcmFormatFloat32,sampleRate:16000,channels:1,interleaved:false) else{return}
                if self.converter==nil || self.sourceRate != copy.format.sampleRate {
                    self.converter=AVAudioConverter(from:copy.format,to:target);self.sourceRate=copy.format.sampleRate
                }
                guard let converter=self.converter,
                      let output=AVAudioPCMBuffer(pcmFormat:target,frameCapacity:AVAudioFrameCount(ceil(Double(copy.frameLength)*16000/copy.format.sampleRate)+64)) else{throw AppFailure("麦克风采样格式不能转换。请选择另一输入设备。")}
                var supplied=false;var error:NSError?
                converter.convert(to:output,error:&error){_,status in
                    if supplied{status.pointee = .noDataNow;return nil};supplied=true;status.pointee = .haveData;return copy
                }
                if let error{throw error}
                guard let data=output.floatChannelData?[0] else{return}
                self.sampleBuffer.append(contentsOf:UnsafeBufferPointer(start:data,count:Int(output.frameLength)))
                while self.sampleBuffer.count>=1280 && self.valid(token) {
                    let chunk=Array(self.sampleBuffer.prefix(1280));self.sampleBuffer.removeFirst(1280)
                    let (text,endpoint)=engine.accept(chunk);let hits=self.matcher.observe(text)
                    if !text.isEmpty || hits>0 {DispatchQueue.main.async{if self.valid(token){event(text,hits)}}}
                    if endpoint{self.matcher.endSegment(text);engine.endSegment()}
                }
            }catch{DispatchQueue.main.async{if self.valid(token){failed("麦克风音频转换中断。请重新选择输入设备后再开始。")}}}
        }
    }
    func release(){invalidate();queue.async{[weak self] in self?.engine=nil;self?.sampleBuffer=[];self?.converter=nil}}
}
final class AudioCapture {
    private let engine=AVAudioEngine()
    private var observer:NSObjectProtocol?
    private var installed=false
    func start(uid:String,worker:RecognitionWorker,token:Int,event:@escaping(String,Int)->Void,failed:@escaping(String)->Void,changed:@escaping()->Void) throws {
        let node=engine.inputNode
        if !uid.isEmpty {
            guard let selected=microphones().first(where:{$0.id==uid}),let unit=node.audioUnit else{throw AppFailure("所选麦克风已断开。请接回设备，或改为系统默认麦克风。")}
            var id=selected.deviceID
            guard AudioUnitSetProperty(unit,kAudioOutputUnitProperty_CurrentDevice,kAudioUnitScope_Global,0,&id,UInt32(MemoryLayout<AudioDeviceID>.size))==noErr else{throw AppFailure("无法打开所选麦克风，请选择系统默认输入后再试。")}
        }
        let format=node.outputFormat(forBus:0)
        guard format.sampleRate>0,format.channelCount>0 else{throw AppFailure("没有可用麦克风。请连接输入设备后重新开始。")}
        node.installTap(onBus:0,bufferSize:2048,format:format){buffer,_ in worker.submit(buffer,token:token,event:event,failed:failed)};installed=true
        engine.prepare();try engine.start()
        observer=NotificationCenter.default.addObserver(forName:.AVAudioEngineConfigurationChange,object:engine,queue:.main){_ in changed()}
    }
    func stop(){if let observer{NotificationCenter.default.removeObserver(observer)};observer=nil;engine.stop();if installed{engine.inputNode.removeTap(onBus:0)};installed=false}
    deinit{stop()}
}
