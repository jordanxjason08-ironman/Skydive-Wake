import AppKit
import SwiftUI
import AVFoundation
import ApplicationServices
import ServiceManagement
import WakeCore

enum WakePhase: String {case paused,preparing,listening,active,opening,testing,error}
final class AppModel: ObservableObject {
    @Published var draftPhrase="唤醒 Skydive"
    @Published var draftMicrophone=""
    @Published var phase:WakePhase = .paused
    @Published var message="点击开始待命，关闭窗口后仍会运行。"
    @Published var validation=""
    @Published var transcript=""
    @Published var testMatched=false
    @Published var devices:[MicrophoneOption]=[]
    @Published var loginEnabled=false
    @Published var permissionHelp=""
    private(set) var enabled=false
    private(set) var testing=false
    var statusChanged:(()->Void)?
    private let store:SettingsStore
    private var settings=WakeSettings()
    private var brokenConfig=false
    private let worker=RecognitionWorker()
    private var capture:AudioCapture?
    private let controller=SkydiveController()
    private var timer:Timer?
    private var testTimer:Timer?
    private var observers=[NSObjectProtocol]()
    private var epoch=0
    private var sleeping=false
    private var lastTranscript=""
    private var capturePreparing=false
    private var opening=false
    private var sessionMessage:String?
    var statusTitle:String {
        switch phase {
        case .paused:return "已暂停"
        case .preparing:return "正在准备"
        case .listening:return "正在待命"
        case .active:return "Skydive 使用中"
        case .opening:return "正在打开 Skydive"
        case .testing:return testMatched ? "听到了":"测试中"
        case .error:return "需要处理"
        }
    }
    init() {
        let support=FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("SkydiveWake")
        store=SettingsStore(url:support.appendingPathComponent("settings.json"))
        do {settings=try store.load()}catch{brokenConfig=true;validation="设置文件无法读取，原文件已保留。保存新设置时会先备份原文件。"}
        draftPhrase=settings.phrase;draftMicrophone=settings.microphoneUID
        refreshDevices();loginEnabled=SMAppService.mainApp.status == .enabled
        let workspace=NSWorkspace.shared.notificationCenter
        for name in [NSWorkspace.didLaunchApplicationNotification,NSWorkspace.didTerminateApplicationNotification] {
            observers.append(workspace.addObserver(forName:name,object:nil,queue:.main){[weak self] notification in
                guard let app=notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,app.bundleIdentifier==SkydiveController.bundleID else{return}
                self?.controller.refresh();self?.reconcile()
            })
        }
        observers.append(workspace.addObserver(forName:NSWorkspace.willSleepNotification,object:nil,queue:.main){[weak self] _ in
            guard let self else{return};self.sleeping=true;self.stopCapture();self.update(.paused,"电脑休眠时暂停采集，唤醒后会恢复待命。")
        })
        observers.append(workspace.addObserver(forName:NSWorkspace.didWakeNotification,object:nil,queue:.main){[weak self] _ in
            guard let self else{return};self.sleeping=false
            DispatchQueue.main.asyncAfter(deadline:.now()+1){[weak self] in self?.reconcile()}
        })
    }
    var shouldResume:Bool {settings.resumeOnLaunch}
    func refreshDevices(){devices=microphones()}
    private func update(_ next:WakePhase,_ text:String) {
        let changed=phase != next || message != text
        if phase != next {phase=next};if message != text {message=text};if changed{statusChanged?()}
    }
    func save()->Bool {
        var next=settings;next.phrase=draftPhrase;next.microphoneUID=draftMicrophone
        do {
            next=try next.validated()
            if brokenConfig,FileManager.default.fileExists(atPath:store.url.path) {
                let backup=store.url.deletingPathExtension().appendingPathExtension("backup-\(UUID().uuidString).json")
                try FileManager.default.copyItem(at:store.url,to:backup)
            }
            try store.save(next);settings=next;draftPhrase=next.phrase;brokenConfig=false;validation="已保存，下次启动仍使用这个唤醒词。"
            if enabled && !testing {stopCapture();reconcile()}
            return true
        }catch let error as SettingsError{validation=error.localizedDescription}
        catch{validation="设置未保存。请检查用户资料目录的写入权限后重试；输入内容和原设置已保留。"}
        return false
    }
    private func saveResume(_ value:Bool){guard !brokenConfig else{return};var next=settings;next.resumeOnLaunch=value;do{try store.save(next);settings=next}catch{validation="待命状态未能保存，下次启动可能需要手动开始。"}}
    func toggle(){if testing{pause()}else if enabled{pause()}else{start()}}
    func start() {
        guard !enabled else{return}
        permissionHelp=""
        guard controller.installedURL != nil else {update(.error,"未找到 Skydive。请先安装 ChatGPT 并完成 Skydive 首次设置，再开始待命。");return}
        guard AXIsProcessTrusted() else{permissionHelp="accessibility";update(.error,"尚未开始待命。请允许 Skydive Wake 使用辅助功能，以便检查和开启 Skydive 语音。");return}
        enabled=true;saveResume(true);installTimer();reconcile()
    }
    func pause(persist:Bool=true){enabled=false;epoch+=1;opening=false;stopCapture();testTimer?.invalidate();testing=false;timer?.invalidate();timer=nil;if persist{saveResume(false)};update(.paused,"已停止本地麦克风。点击开始可恢复待命。")}
    func shutdown(){pause(persist:false);worker.release()}
    private func installTimer(){guard timer==nil else{return};timer=Timer.scheduledTimer(withTimeInterval:1.5,repeats:true){[weak self] _ in self?.reconcile()};timer?.tolerance=0.3}
    private func stopCapture(){epoch+=1;capturePreparing=false;capture?.stop();capture=nil;worker.release()}
    func reconcile() {
        guard enabled,!testing,!sleeping,!opening else{return}
        guard AXIsProcessTrusted() else{permissionHelp="accessibility";enabled=false;stopCapture();update(.error,"辅助功能权限已撤回，本地监听已停止。请重新允许后开始待命。");return}
        let state=controller.probe()
        switch state.kind {
        case .active:
            if capture != nil || capturePreparing {stopCapture()}
            update(.active,sessionMessage ?? "保持现有会话，不重复打开或切换模式。会话关闭后自动恢复监听。")
        case .unknown:
            if capture != nil || capturePreparing {stopCapture()}
            update(.active,"Skydive 状态暂未确认，先保持现状；正在低频检查，不会重复启动。")
        case .inactive,.typing:
            sessionMessage=nil
            if capture==nil && !capturePreparing{beginCapture(phrase:settings.phrase,uid:settings.microphoneUID,isTest:false)}
            else if capture != nil {update(.listening,state.kind == .typing ? "Skydive 当前是打字模式；说“\(settings.phrase)”即可开启语音。":"在句中说到“\(settings.phrase)”就会唤醒，不用特意停顿。")}
        }
    }
    private func beginCapture(phrase:String,uid:String,isTest:Bool) {
        capturePreparing=true;epoch+=1;let token=epoch
        update(.preparing,isTest ? "正在准备本地试说，不会打开 Skydive。":"正在准备本地识别。")
        switch AVCaptureDevice.authorizationStatus(for:.audio) {
        case .authorized:prepareAudio(phrase:phrase,uid:uid,isTest:isTest,token:token)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for:.audio){[weak self] allowed in DispatchQueue.main.async {
                guard let self,self.epoch==token else{return}
                if allowed{self.prepareAudio(phrase:phrase,uid:uid,isTest:isTest,token:token)}else{self.audioDenied()}
            }}
        default:audioDenied()
        }
    }
    private func audioDenied(){timer?.invalidate();timer=nil;stopCapture();capturePreparing=false;enabled=false;testing=false;permissionHelp="microphone";update(.error,"麦克风未授权，尚未开始采集。请在系统设置中允许后再开始。")}
    private func prepareAudio(phrase:String,uid:String,isTest:Bool,token:Int) {
        do {
            let resources=try ModelResources.bundled()
            worker.prepare(resources:resources,phrase:phrase){[weak self] result in
                guard let self,self.epoch==token else{return}
                switch result {
                case .failure(let error):self.fail(error.localizedDescription)
                case .success(let workerToken):
                    do {
                        let audio=AudioCapture()
                        try audio.start(uid:uid,worker:self.worker,token:workerToken,event:{[weak self] text,hits in
                            guard let self,self.epoch==token else{return}
                            if self.testing {
                                if self.transcript != text {self.transcript=String(text.suffix(100))}
                                if hits>0{self.testMatched=true;self.update(.testing,"听到了“\(phrase)”。测试不会打开 Skydive。")}
                            }else if hits>0{self.handoff()}
                        },failed:{[weak self] error in if self?.epoch==token{self?.fail(error)}},changed:{[weak self] in
                            guard let self,self.epoch==token else{return};self.stopCapture()
                            if self.testing{self.testing=false;self.testTimer?.invalidate();self.transcript=""
                                if !self.enabled{self.refreshDevices();self.update(.paused,"输入设备发生变化，试说已停止。请检查麦克风选择后再试。");return}}
                            self.refreshDevices();DispatchQueue.main.asyncAfter(deadline:.now()+0.5){[weak self] in self?.reconcile()}
                        })
                        self.capture=audio;self.capturePreparing=false
                        self.permissionHelp=""
                        self.update(isTest ? .testing:.listening,isTest ? "请在 15 秒内说“\(phrase)”。只检查识别，不打开 Skydive。":"在句中说到“\(phrase)”就会唤醒，不用特意停顿。")
                        if isTest{self.testTimer=Timer.scheduledTimer(withTimeInterval:15,repeats:false){[weak self] _ in self?.finishTest()}}
                    }catch{self.fail(error.localizedDescription)}
                }
            }
        }catch{fail(error.localizedDescription)}
    }
    private func fail(_ reason:String){enabled=false;testing=false;opening=false;stopCapture();testTimer?.invalidate();timer?.invalidate();timer=nil;update(.error,reason)}
    func beginTest() {
        if testing{finishTest();return}
        var input=settings;input.phrase=draftPhrase
        do {input=try input.validated()}catch{validation=error.localizedDescription;return}
        guard !opening else{return}
        stopCapture();testing=true;testMatched=false;transcript="";permissionHelp=""
        beginCapture(phrase:input.phrase,uid:draftMicrophone,isTest:true)
    }
    func finishTest(){let matched=testMatched;stopCapture();testing=false;transcript="";testTimer?.invalidate();testTimer=nil
        if enabled{reconcile()}else{update(.paused,matched ? "试说已完成，识别成功。点击开始待命可启用唤醒。":"试说结束。未命中时请检查唤醒词、输入设备或靠近麦克风再试。")}
    }
    private func handoff() {
        guard enabled,!opening,!testing else{return}
        stopCapture();opening=true;let token=epoch
        let state=controller.probe(detailed:true)
        guard state.kind.wakeAction != .none else{opening=false;reconcile();return}
        if state.kind.wakeAction == .enterVoice {
            update(.opening,"已听到唤醒词，正在将现有打字窗口切换为语音。")
            connectVoice(token:token)
            return
        }
        guard let url=controller.installedURL else{fail("Skydive 安装入口已不可用，请在 ChatGPT 中重新完成设置。");return}
        update(.opening,"已听到唤醒词，正在打开 Skydive 语音。")
        let config=NSWorkspace.OpenConfiguration();config.activates=true
        NSWorkspace.shared.openApplication(at:url,configuration:config){[weak self] app,error in
            DispatchQueue.main.async {
                guard let self,self.epoch==token,self.enabled else{return}
                if error != nil || app==nil {self.fail("没有成功打开 Skydive。请检查安装并从 ChatGPT 手动打开一次后再试。");return}
                self.connectVoice(token:token)
            }
        }
        DispatchQueue.main.asyncAfter(deadline:.now()+9){[weak self] in
            guard let self,self.epoch==token,self.opening else{return}
            self.opening=false;self.fail("打开 Skydive 的结果尚未确认。请查看应用窗口，再手动开始待命；不会自动重复打开。")
        }
    }
    private func connectVoice(token:Int){
        DispatchQueue.global(qos:.utility).async { [weak self] in
            let result=SkydiveController().ensureListening()
            DispatchQueue.main.async {
                guard let self,self.epoch==token,self.enabled else{return}
                self.opening=false
                self.sessionMessage=result=="listening" ? "Skydive 已进入语音收听。守护继续运行，回到打字模式或关闭会话后恢复待命。":result
                self.update(.active,self.sessionMessage!)
            }
        }
    }
    func openPermissionSettings(){
        let pane=permissionHelp=="microphone" ? "Privacy_Microphone":"Privacy_Accessibility"
        if let url=URL(string:"x-apple.systempreferences:com.apple.preference.security?\(pane)"){NSWorkspace.shared.open(url)}
    }
    func setLogin(_ enabled:Bool){
        do {
            if enabled{try SMAppService.mainApp.register()}else{try SMAppService.mainApp.unregister()}
            loginEnabled=SMAppService.mainApp.status == .enabled
            if enabled && !loginEnabled {validation="登录启动需要系统确认。请在登录项中允许 Skydive Wake。"}
        }catch{validation="登录启动未更改，请在系统设置的登录项中检查后重试。";loginEnabled=SMAppService.mainApp.status == .enabled}
    }
}
