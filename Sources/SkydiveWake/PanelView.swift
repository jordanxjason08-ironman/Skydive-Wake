import SwiftUI
import AppKit

struct WakeStyle {
    static let ink=Color(red:24/255,green:50/255,blue:43/255)
    static let accent=Color(red:33/255,green:95/255,blue:72/255)
    static let muted=Color(red:84/255,green:105/255,blue:94/255)
    static let background=Color(red:243/255,green:245/255,blue:242/255)
    static let line=Color(red:211/255,green:220/255,blue:212/255)
}
struct PanelView: View {
    @ObservedObject var model:AppModel
    let quit:()->Void
    @State private var advanced=false
    @State private var contentHeight:CGFloat=520
    var body:some View {
        ScrollView {
            panelContent.fixedSize(horizontal:false,vertical:true).onGeometryChange(for:CGFloat.self){$0.size.height}action:{height in
                guard height>0,abs(contentHeight-height)>1 else{return}
                contentHeight=height
                DispatchQueue.main.async{NotificationCenter.default.post(name:.init("SkydiveWake.layout"),object:nil,userInfo:["height":max(200,height)])}
            }
        }.frame(width:360,height:min(max(200,contentHeight),max(200,(NSScreen.main?.visibleFrame.height ?? 800)-90))).background(WakeStyle.background)
    }
    private var panelContent:some View {
        VStack(alignment:.leading,spacing:0){
            HStack{Text("Skydive Wake").font(.system(size:16,weight:.semibold));Spacer();Button{advanced.toggle();model.refreshDevices()}label:{Image(systemName:"slider.horizontal.3")}.buttonStyle(.plain).help("设置").accessibilityLabel("显示更多设置")}.padding(.bottom,18)
            HStack(alignment:.top,spacing:10){
                Circle().fill(model.phase == .error ? Color.red:model.phase == .paused ? Color.secondary:WakeStyle.accent).frame(width:7,height:7).padding(.top,5)
                VStack(alignment:.leading,spacing:4){Text(model.statusTitle).font(.system(size:14,weight:.semibold));Text(model.message).font(.system(size:12)).foregroundStyle(WakeStyle.muted).fixedSize(horizontal:false,vertical:true)}
            }.padding(.bottom,18)
            if !model.permissionHelp.isEmpty {Button(model.permissionHelp=="microphone" ? "打开麦克风设置":"打开辅助功能设置"){model.openPermissionSettings()}.padding(.bottom,14)}
            Text("唤醒词").fontWeight(.medium).padding(.bottom,6)
            HStack(spacing:6){TextField("例如：你好",text:$model.draftPhrase).textFieldStyle(.roundedBorder).font(.system(size:16)).onSubmit{_ = model.save()}.accessibilityLabel("唤醒词");Button("保存"){_ = model.save()}.help("保存唤醒词与麦克风")}
            Text("回车或点击保存；在句中说到即可唤醒。").font(.system(size:12)).foregroundStyle(WakeStyle.muted).padding(.top,5).padding(.bottom,16)
            Text("麦克风").fontWeight(.medium).padding(.bottom,6)
            Picker("麦克风",selection:$model.draftMicrophone){Text("系统默认麦克风").tag("");ForEach(model.devices){device in Text(device.name).tag(device.id)};if !model.draftMicrophone.isEmpty && !model.devices.contains(where:{$0.id==model.draftMicrophone}){Text("已断开的麦克风").tag(model.draftMicrophone)}}.labelsHidden().accessibilityLabel("麦克风").padding(.bottom,16)
            if !model.validation.isEmpty{Text(model.validation).font(.system(size:12)).foregroundStyle(WakeStyle.muted).fixedSize(horizontal:false,vertical:true).padding(.bottom,12).accessibilityLabel("保存结果：\(model.validation)")}
            HStack(spacing:8){
                Button{model.beginTest()}label:{Label(model.testing ? "结束测试":"测试唤醒",systemImage:model.testing ? "stop.fill":"play.fill").frame(maxWidth:.infinity)}.buttonStyle(.borderedProminent).tint(WakeStyle.accent)
                Button(model.enabled || model.testing ? "暂停":"开始待命"){model.toggle()}.frame(minWidth:86)
            }.controlSize(.large).disabled(model.phase == .opening || model.phase == .preparing)
            if model.testing || !model.transcript.isEmpty {
                Text(model.transcript.isEmpty ? "等待你说话…":model.transcript).font(.system(size:13)).textSelection(.enabled).lineLimit(3).padding(.top,12)
                if model.testMatched{Label("唤醒词已命中",systemImage:"checkmark.circle.fill").font(.system(size:12)).foregroundStyle(WakeStyle.accent).padding(.top,4)}
            }
            if advanced {
                Divider().padding(.vertical,14)
                Toggle("登录后启动",isOn:Binding(get:{model.loginEnabled},set:{model.setLogin($0)})).toggleStyle(.switch).controlSize(.small)
                Text("开始或暂停的状态会记住，下次打开按上次状态恢复。音频仅在内存处理，不保存录音。").font(.system(size:12)).foregroundStyle(WakeStyle.muted).fixedSize(horizontal:false,vertical:true).padding(.top,8)
                Text("版本 \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—") · 本地识别 · MIT 开源").font(.system(size:12)).foregroundStyle(WakeStyle.muted).padding(.top,8)
            }
            Divider().padding(.top,16).padding(.bottom,12)
            Text("关闭设置后继续待命。暂停或退出会停止麦克风采集。").font(.system(size:12)).foregroundStyle(WakeStyle.muted).fixedSize(horizontal:false,vertical:true)
            HStack{Button("设置…"){advanced.toggle();model.refreshDevices()}.buttonStyle(.link);Spacer();Text("本地唤醒").font(.system(size:12)).foregroundStyle(WakeStyle.muted);Spacer();Button("退出",action:quit).buttonStyle(.link)}.padding(.top,12)
        }.font(.system(size:13)).foregroundStyle(WakeStyle.ink).padding(20).frame(width:360).background(WakeStyle.background)
    }
}
