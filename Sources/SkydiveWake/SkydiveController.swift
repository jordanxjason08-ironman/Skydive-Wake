import AppKit
import ApplicationServices
import WakeCore

struct SessionState {
    typealias Kind=TargetSessionKind
    let kind: Kind
    let voice: String
}
final class SkydiveController {
    static let bundleID="com.openai.sky.dive"
    private var cachedApp: NSRunningApplication?
    private var cachedButton:AXUIElement?
    private var visibleWindowIDs=Set<Int>()
    private var lastScan:Double = -.infinity
    var installedURL: URL? {NSWorkspace.shared.urlForApplication(withBundleIdentifier:Self.bundleID)}
    func refresh(){cachedApp=NSRunningApplication.runningApplications(withBundleIdentifier:Self.bundleID).first;cachedButton=nil;lastScan = -.infinity}
    func attribute(_ element: AXUIElement,_ key: String)->CFTypeRef? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element,key as CFString,&value) == .success else{return nil}
        return value
    }
    func probe(detailed: Bool=false)->SessionState {
        if cachedApp==nil || cachedApp?.isTerminated==true {refresh()}
        guard let app=cachedApp else{return SessionState(kind:.inactive,voice:"not-running")}
        let rows=(CGWindowListCopyWindowInfo([.optionOnScreenOnly,.excludeDesktopElements],kCGNullWindowID) as? [[String:Any]] ?? []).filter {($0[kCGWindowOwnerPID as String] as? Int)==Int(app.processIdentifier)}
        let compact=rows.contains {row in
            guard let bounds=row[kCGWindowBounds as String] as? [String:Any],let w=bounds["Width"] as? Double,let h=bounds["Height"] as? Double else{return false}
            return w>=200 && w<=1000 && h>=32 && h<=400 && (row[kCGWindowAlpha as String] as? Double ?? 0)>0.05
        }
        let ids=Set(rows.compactMap{$0[kCGWindowNumber as String] as? Int})
        if ids != visibleWindowIDs {visibleWindowIDs=ids;cachedButton=nil;lastScan = -.infinity}
        if rows.isEmpty {return SessionState(kind:.inactive,voice:"inactive")}
        // A visible composer can still be typing. Read its known microphone
        // control first; cached AX elements avoid a full walk every timer tick.
        if AXIsProcessTrusted(),let (_,voice)=microphone(app.processIdentifier,forceScan:detailed){return SessionState(kind:.observed(voice:voice,visible:true),voice:voice)}
        return SessionState(kind:compact ? .active:.unknown,voice:"unconfirmed")
    }
    private func buttonVoice(_ element:AXUIElement)->String? {
        guard attribute(element,kAXRoleAttribute) as? String == kAXButtonRole else{return nil}
        let label=((attribute(element,kAXDescriptionAttribute) as? String) ?? (attribute(element,kAXTitleAttribute) as? String) ?? "").lowercased()
        switch label {
        case "speak to skydive":return "typing"
        case "unmute microphone":return "muted"
        case "cancel voice connection":return "connecting"
        case "mute microphone", "expand voice input":
            let value=(attribute(element,kAXValueAttribute) as? String ?? "").lowercased()
            if value=="listening"{return "listening"}
            return label=="mute microphone" ? "connecting":nil
        default:return nil
        }
    }
    func microphone(_ pid: pid_t,forceScan:Bool=false)->(AXUIElement,String)? {
        if !forceScan,let button=cachedButton,let voice=buttonVoice(button){return(button,voice)}
        cachedButton=nil
        let now=ProcessInfo.processInfo.systemUptime
        guard forceScan || now-lastScan>=3 else{return nil}
        lastScan=now
        let app=AXUIElementCreateApplication(pid);AXUIElementSetMessagingTimeout(app,0.035)
        var queue=(attribute(app,kAXWindowsAttribute) as? [AXUIElement] ?? []).map{($0,0)}
        var seen:[CFHashCode:[AXUIElement]]=[:];var count=0;var active:AXUIElement?
        let deadline=ProcessInfo.processInfo.systemUptime+0.3
        while !queue.isEmpty && count<160 && ProcessInfo.processInfo.systemUptime<deadline {
            let (e,depth)=queue.removeFirst();count+=1
            let hash=CFHash(e);if (seen[hash] ?? []).contains(where:{CFEqual($0,e)}){continue};seen[hash,default:[]].append(e)
            let role=attribute(e,kAXRoleAttribute) as? String ?? ""
            if role==kAXButtonRole {
                if let voice=buttonVoice(e){cachedButton=e;return(e,voice)}
                let label=((attribute(e,kAXDescriptionAttribute) as? String) ?? (attribute(e,kAXTitleAttribute) as? String) ?? "").lowercased()
                if label=="expand voice input" || label=="stop skydive" {active=e}
            }
            if depth<9 && role != kAXMenuBarRole {queue.append(contentsOf:(attribute(e,kAXChildrenAttribute) as? [AXUIElement] ?? []).map{($0,depth+1)})}
        }
        return active.map{($0,"active")}
    }
    // Called after a wake match: either a new App or an existing typing composer.
    func ensureListening()->String {
        refresh();guard let pid=cachedApp?.processIdentifier else{return "Skydive 未能启动。请先从 ChatGPT 完成首次设置。"}
        guard AXIsProcessTrusted() else{return "Skydive 已打开；请允许 Skydive Wake 使用辅助功能后再试。"}
        var pressed=Set<String>();let deadline=ProcessInfo.processInfo.systemUptime+6
        while ProcessInfo.processInfo.systemUptime<deadline {
            if let (button,voice)=microphone(pid,forceScan:true) {
                if voice=="listening" {return "listening"}
                if ["typing","muted"].contains(voice) && !pressed.contains(voice) {
                    guard AXUIElementPerformAction(button,kAXPressAction as CFString) == .success else{return "Skydive 已打开，语音按钮未能启用。请查看 Skydive 的麦克风权限。"}
                    pressed.insert(voice)
                }
            }
            Thread.sleep(forTimeInterval:0.15)
        }
        return "Skydive 已打开，但语音收听尚未确认。请查看它的麦克风或连接状态。"
    }
}
