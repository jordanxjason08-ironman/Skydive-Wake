import AppKit

@main
struct SetupFrame {
    static func main() {
        render("setup") {
            text("01  /  设置", 96, 126, 800, 44, 24, .medium, accent)
            text("设置你的唤醒词", 96, 252, 850, 100, 68, .semibold)
            text("Choose your wake phrase", 96, 358, 850, 60, 36, .regular, muted)

            text("比如“你好 Skydive”", 96, 520, 830, 72, 43, .medium)
            text("Your phrase. Your shortcut to voice.", 96, 601, 830, 90, 30, .regular, muted)

            // Preserve every pixel below the original 44-pixel title bar.
            // A quiet exterior bracket points to the real phrase field.
            NSGraphicsContext.saveGraphicsState()
            let shadow = NSShadow()
            shadow.shadowColor = ink.withAlphaComponent(0.12)
            shadow.shadowBlurRadius = 32
            shadow.shadowOffset = NSSize(width: 0, height: -10)
            shadow.set()
            box(1010, 116, 720, 788, .white, 25)
            NSGraphicsContext.restoreGraphicsState()
            image("media/video-src/assets/typing.png", 1010, 116, 720, 788, true)

            let marker = NSBezierPath()
            marker.lineWidth = 2.5
            marker.lineCapStyle = .round
            marker.lineJoinStyle = .round
            marker.move(to: NSPoint(x: 998, y: H - 414))
            marker.line(to: NSPoint(x: 984, y: H - 414))
            marker.line(to: NSPoint(x: 984, y: H - 470))
            marker.line(to: NSPoint(x: 998, y: H - 470))
            marker.move(to: NSPoint(x: 984, y: H - 442))
            marker.line(to: NSPoint(x: 915, y: H - 442))
            accent.setStroke()
            marker.stroke()
        }
    }
}
