import AppKit
@main struct InstallFrame {
    static func main(){render("install"){
        text("下载 DMG，拖出 App，开始使用",96,92,1730,105,73,.semibold)
        text("Download DMG. Drag out the app. Open.",100,210,1700,65,36,.medium,muted)
        box(96,337,1730,340,NSColor.white,24)
        text(".dmg",190,403,400,95,84,.semibold,accent)
        text("Mac 安装包 / Mac installer",184,532,450,60,28,.medium,muted)
        text("→",760,425,180,120,95,.regular,accent)
        image("media/video-src/assets/AppIcon.icns",1120,369,220,220)
        text("Skydive Wake.app",1054,590,600,52,32,.medium)
        text("github.com/jordanxjason08-ironman/Skydive-Wake",100,742,1720,66,42,.medium)
        text("Apple Silicon · macOS 26+ · 免费开源 / Free & open source",100,830,1720,55,30,.regular,muted)
        text("公开测试版，尚未公证 · Public test build, not notarized",100,900,1720,45,26,.regular,muted)
    }}
}
