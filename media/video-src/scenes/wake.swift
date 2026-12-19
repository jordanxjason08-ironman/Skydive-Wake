import AppKit

@main
struct WakeFrame {
    static func main() {
        render("wake") {
            box(96, 72, 58, 6, accent, 3)
            text("后台待命，说到就开启语音", 96, 110, 1728, 88, 64, .semibold)
            text("Stay ready. Speak to start voice.", 96, 206, 1728, 60, 36, .regular, muted)

            text("说出你的唤醒词", 96, 365, 1000, 54, 30, .medium, muted)
            text("你好 Skydive", 96, 438, 1080, 132, 96, .semibold, accent)
            box(96, 600, 92, 4, accent, 2)
            text("打字状态也能唤醒语音", 96, 654, 1050, 62, 44, .medium)
            text("Wake voice from typing mode, too.", 96, 728, 1060, 54, 31, .regular, muted)

            // Preserve the complete native reference and its 720:832 aspect ratio.
            image("media/video-src/assets/voice-active.png", 1249, 296, 575, 575 * 788 / 720, true)
            text("已有语音会话 · 原生界面参考", 1249, 970, 575, 28, 20, .regular, muted)
        }
    }
}
