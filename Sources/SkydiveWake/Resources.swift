import Foundation
import CSpeech
import AVFoundation
import WakeCore

struct AppFailure: LocalizedError {
    let message: String
    var errorDescription: String? {message}
    init(_ message: String){self.message=message}
}
struct ModelResources {
    let directory: URL
    var vad: URL {directory.appendingPathComponent("silero_vad.onnx")}
    static func bundled() throws -> ModelResources {
        let args=CommandLine.arguments
        if let i=args.firstIndex(of:"--model-dir"),args.count>i+1{return try validate(URL(fileURLWithPath:args[i+1]))}
        guard let resources=Bundle.main.resourceURL else {throw AppFailure("找不到 App 资源。请重新安装完整安装包。")}
        return try validate(resources.appendingPathComponent("Models"))
    }
    static func validate(_ directory: URL) throws -> ModelResources {
        for name in ["encoder.int8.onnx","decoder.onnx","joiner.int8.onnx","tokens.txt","bpe.vocab","silero_vad.onnx"] {
            guard FileManager.default.isReadableFile(atPath:directory.appendingPathComponent(name).path) else {
                throw AppFailure("识别资源缺少 \(name)。请重新安装完整 App；当前配置仍保留。")
            }
        }
        return ModelResources(directory:directory)
    }
}
final class SpeechEngine {
    private var pointer: OpaquePointer
    init(resources: ModelResources,phrase: String,vad: Bool=true) throws {
        guard let p=sw_create(resources.directory.path,resources.vad.path,decoderHotwords(for:phrase),vad ? 1:0) else {
            throw AppFailure("本地识别模型未能加载。请重新安装完整 App 后再试。")
        }
        pointer=p
    }
    deinit {sw_destroy(pointer)}
    var fedSamples: Int64 {sw_fed_samples(pointer)}
    func accept(_ samples: [Float]) -> (String,Bool) {
        let text=samples.withUnsafeBufferPointer {p in String(cString:sw_accept(pointer,p.baseAddress,Int32(p.count)))}
        return (text,sw_endpoint(pointer) != 0)
    }
    func endSegment(){sw_reset_segment(pointer)}
    func restart(){sw_restart(pointer)}
}
func readSamples(_ url: URL) throws -> [Float] {
    let file=try AVAudioFile(forReading:url)
    let format=file.processingFormat
    guard file.length>0,file.length<16000*60*10,
          let input=AVAudioPCMBuffer(pcmFormat:format,frameCapacity:AVAudioFrameCount(file.length)),
          let target=AVAudioFormat(commonFormat:.pcmFormatFloat32,sampleRate:16000,channels:1,interleaved:false),
          let converter=AVAudioConverter(from:format,to:target) else {throw AppFailure("测试音频格式不支持。请使用短于十分钟的 WAV。")}
    try file.read(into:input)
    let count=AVAudioFrameCount(ceil(Double(input.frameLength)*16000/format.sampleRate)+1024)
    guard let output=AVAudioPCMBuffer(pcmFormat:target,frameCapacity:count) else {throw AppFailure("无法准备测试音频。")}
    var supplied=false;var error: NSError?
    converter.convert(to:output,error:&error){_,status in
        if supplied {status.pointee = .endOfStream;return nil}
        supplied=true;status.pointee = .haveData;return input
    }
    if let error {throw error}
    guard let data=output.floatChannelData?[0] else {throw AppFailure("测试音频没有有效数据。")}
    return Array(UnsafeBufferPointer(start:data,count:Int(output.frameLength)))
}
func runReplay() -> Int32 {
    do {
        let args=CommandLine.arguments
        guard let i=args.firstIndex(of:"--replay"),args.count>i+1 else {throw AppFailure("请提供 --replay WAV 文件路径。")}
        let phrase: String
        if let p=args.firstIndex(of:"--phrase"),args.count>p+1 {phrase=args[p+1]}else{phrase="唤醒 Skydive"}
        var settings=WakeSettings();settings.phrase=phrase;_ = try settings.validated()
        let engine=try SpeechEngine(resources:ModelResources.bundled(),phrase:phrase,vad:!args.contains("--no-vad"))
        var audio=try readSamples(URL(fileURLWithPath:args[i+1]));audio=Array(repeating:0,count:8000)+audio+Array(repeating:0,count:24000)
        var matcher=WakeMatcher(phrase:phrase);var hits=0;var final=""
        let start=ProcessInfo.processInfo.systemUptime
        for offset in stride(from:0,to:audio.count,by:1280) {
            let chunk=Array(audio[offset..<min(offset+1280,audio.count)])
            let (text,endpoint)=engine.accept(chunk);hits+=matcher.observe(text);if !text.isEmpty{final=text}
            if endpoint {matcher.endSegment(text);engine.endSegment()}
        }
        var result: [String:Any]=["source":"file-replay","decoder_hotwords":decoderHotwords(for:phrase),"wake_count":hits,"audio_seconds":Double(audio.count)/16000,"inference_audio_seconds":Double(engine.fedSamples)/16000,"elapsed_seconds":ProcessInfo.processInfo.systemUptime-start,"microphone_opened":false,"onnx_runtime":String(cString:sw_runtime_version())]
        if args.contains("--show-text"){result["text"]=final}
        let data=try JSONSerialization.data(withJSONObject:result,options:[.sortedKeys]);print(String(decoding:data,as:UTF8.self));return 0
    }catch{fputs("\(error.localizedDescription)\n",stderr);return 1}
}
