import AppKit

@main
struct IntroFrame {
    static func main() {
        render("intro") {
            box(96, 109, 42, 7, accent, 3)
            text("Skydive Wake", 160, 83, 1000, 70, 46, .semibold)
            text("说一句，\n唤醒 Skydive。", 96, 264, 1220, 330, 118, .bold)
            text("Say it. Wake Skydive.", 101, 621, 1110, 70, 49, .medium, muted)

            let wash = NSColor(srgbRed: 227/255, green: 235/255, blue: 225/255, alpha: 1)
            box(1300, 282, 500, 500, wash, 250)
            image("media/video-src/assets/AppIcon.icns", 1360, 341, 380, 380)

            box(96, 841, 68, 3, accent)
            text("本地识别 · 离线唤醒 · 免费开源", 96, 880, 1400, 64, 35, .medium, accent)
        }
    }
}
