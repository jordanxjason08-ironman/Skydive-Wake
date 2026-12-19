import AppKit
import SwiftUI
final class AppDelegate:NSObject,NSApplicationDelegate,NSWindowDelegate {
    private var model:AppModel!
    private var statusItem:NSStatusItem!
    private var window:NSWindow?
    private var distributedObserver:NSObjectProtocol?
    private var preferredHeight:CGFloat=520
    private var layoutObserver:NSObjectProtocol?
    func applicationDidFinishLaunching(_ notification:Notification) {
        let id=Bundle.main.bundleIdentifier ?? "app.skydivewake"
        if NSRunningApplication.runningApplications(withBundleIdentifier:id).contains(where:{$0.processIdentifier != getpid()}) {
            DistributedNotificationCenter.default().postNotificationName(.init("app.skydivewake.showSettings"),object:nil,userInfo:nil,deliverImmediately:true)
            NSApp.terminate(nil);return
        }
        NSApp.setActivationPolicy(.accessory)
        installMenu()
        model=AppModel();model.statusChanged={[weak self] in self?.refreshIcon()}
        statusItem=NSStatusBar.system.statusItem(withLength:NSStatusItem.variableLength)
        if let button=statusItem.button {
            button.target=self;button.action=#selector(togglePanel);button.sendAction(on:[.leftMouseUp,.rightMouseUp]);button.setAccessibilityLabel("Skydive Wake")
        }
        refreshIcon()
        layoutObserver=NotificationCenter.default.addObserver(forName:.init("SkydiveWake.layout"),object:nil,queue:.main){[weak self] notification in self?.fitWindow(height:notification.userInfo?["height"] as? CGFloat)}
        distributedObserver=DistributedNotificationCenter.default().addObserver(forName:.init("app.skydivewake.showSettings"),object:nil,queue:.main){[weak self] _ in self?.showSettings()}
        if model.shouldResume{model.start()}else{showSettings()}
        if CommandLine.arguments.contains("--show-settings"){showSettings()}
    }
    private func installMenu(){
        let root=NSMenu()
        let appItem=NSMenuItem();root.addItem(appItem);let app=NSMenu();appItem.submenu=app
        let settings=app.addItem(withTitle:"设置…",action:#selector(showSettings),keyEquivalent:",");settings.target=self
        app.addItem(.separator());app.addItem(withTitle:"隐藏 Skydive Wake",action:#selector(NSApplication.hide(_:)),keyEquivalent:"h")
        app.addItem(.separator());let quit=app.addItem(withTitle:"退出 Skydive Wake",action:#selector(quitApp),keyEquivalent:"q");quit.target=self
        let editItem=NSMenuItem(title:"编辑",action:nil,keyEquivalent:"");let edit=NSMenu(title:"编辑");editItem.submenu=edit;root.addItem(editItem)
        edit.addItem(withTitle:"剪切",action:#selector(NSText.cut(_:)),keyEquivalent:"x")
        edit.addItem(withTitle:"复制",action:#selector(NSText.copy(_:)),keyEquivalent:"c")
        edit.addItem(withTitle:"粘贴",action:#selector(NSText.paste(_:)),keyEquivalent:"v")
        edit.addItem(withTitle:"全选",action:#selector(NSText.selectAll(_:)),keyEquivalent:"a")
        let windowItem=NSMenuItem(title:"窗口",action:nil,keyEquivalent:"");let menu=NSMenu(title:"窗口");windowItem.submenu=menu;root.addItem(windowItem)
        let close=menu.addItem(withTitle:"关闭设置",action:#selector(closeSettings),keyEquivalent:"w");close.target=self
        NSApp.mainMenu=root
    }
    private func refreshIcon(){
        guard statusItem != nil,model != nil else{return}
        let name=model.phase == .paused ? "mic.slash":model.phase == .error ? "exclamationmark.circle":"waveform"
        statusItem.button?.image=NSImage(systemSymbolName:name,accessibilityDescription:"Skydive Wake：\(model.statusTitle)")
        statusItem.button?.toolTip="Skydive Wake · \(model.statusTitle)"
    }
    @objc private func togglePanel(){
        if NSApp.currentEvent?.type == .rightMouseUp {
            let menu=NSMenu();menu.addItem(withTitle:"Skydive Wake · \(model.statusTitle)",action:nil,keyEquivalent:"")
            menu.addItem(.separator());let pause=menu.addItem(withTitle:model.enabled ? "暂停待命":"开始待命",action:#selector(toggleRun),keyEquivalent:"");pause.target=self
            let settings=menu.addItem(withTitle:"设置…",action:#selector(showSettings),keyEquivalent:",");settings.target=self
            let quit=menu.addItem(withTitle:"退出 Skydive Wake",action:#selector(quitApp),keyEquivalent:"q");quit.target=self
            statusItem.menu=menu;statusItem.button?.performClick(nil);statusItem.menu=nil;return
        }
        if window?.isVisible == true{window?.orderOut(nil)}else{showSettings()}
    }
    private func fitWindow(height:CGFloat?=nil){
        if let height{preferredHeight=height}
        guard let window,window.isVisible else{return}
        let proposed=preferredHeight
        guard proposed>100 else{return}
        let size=NSSize(width:360,height:min(max(200,proposed),max(200,(window.screen?.visibleFrame.height ?? 800)-90)))
        let top=window.frame.maxY
        window.setContentSize(NSSize(width:360,height:size.height))
        window.setFrameOrigin(NSPoint(x:window.frame.minX,y:max((window.screen?.visibleFrame.minY ?? 0)+8,top-window.frame.height)))
    }
    @objc private func toggleRun(){model.toggle()}
    @objc func showSettings(){
        model.refreshDevices()
        if window==nil {
            let hosting=NSHostingView(rootView:PanelView(model:model,quit:{[weak self] in self?.quitApp()}))
            hosting.sizingOptions=[]
            let panel=NSPanel(contentRect:NSRect(x:0,y:0,width:360,height:520),styleMask:[.titled,.closable,.utilityWindow],backing:.buffered,defer:false)
            panel.title="Skydive Wake";panel.contentView=hosting;panel.isReleasedWhenClosed=false;panel.delegate=self;panel.level = .floating
            panel.contentMinSize=NSSize(width:360,height:200)
            panel.hidesOnDeactivate=false;window=panel
        }
        if let button=statusItem.button,let statusWindow=button.window {
            let rect=statusWindow.convertToScreen(button.frame)
            let screen=statusWindow.screen ?? NSScreen.main
            let frame=window!.frame;let right=screen?.visibleFrame.maxX ?? rect.maxX
            window!.setFrameOrigin(NSPoint(x:min(rect.maxX-frame.width,right-frame.width-8),y:rect.minY-frame.height-6))
        }else{window?.center()}
        window?.makeKeyAndOrderFront(nil);fitWindow();NSApp.activate(ignoringOtherApps:true)
    }
    @objc private func closeSettings(){window?.orderOut(nil)}
    func windowShouldClose(_ sender:NSWindow)->Bool{sender.orderOut(nil);return false}
    func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool{false}
    func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows flag:Bool)->Bool{showSettings();return true}
    @objc private func quitApp(){model?.shutdown();NSApp.terminate(nil)}
    func applicationWillTerminate(_ notification:Notification){model?.shutdown()}
}
