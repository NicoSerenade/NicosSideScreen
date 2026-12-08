import AppKit

/// Fork: the menu bar version of the app icon — the same display with a
/// tablet in front of its lower-right corner, drawn as a one-colour
/// "template" image. macOS tints template images itself (black or white to
/// match the menu bar, dimmed when `appearsDisabled`), which is what Apple's
/// guidelines ask of menu bar icons; the full-colour app icon would look out
/// of place there.
///
/// It is drawn with vector paths at whatever scale the screen needs, so it
/// stays sharp on Retina and non-Retina displays alike.
enum MenuBarIcon {
    static func make() -> NSImage {
        let image = NSImage(size: NSSize(width: 20, height: 16), flipped: true) { _ in
            guard let ctx = NSGraphicsContext.current?.cgContext else { return false }
            ctx.setFillColor(NSColor.black.cgColor)
            ctx.setStrokeColor(NSColor.black.cgColor)

            // Measured in points, y grows downwards (flipped: true).
            let display = CGRect(x: 1, y: 1.5, width: 14, height: 9.5)
            let tablet = CGRect(x: 12, y: 5.5, width: 6.5, height: 9.5)
            let line: CGFloat = 1.4
            let gap: CGFloat = 1.6

            // Display outline and its stand.
            ctx.setLineWidth(line)
            ctx.addPath(CGPath(roundedRect: display.insetBy(dx: line / 2, dy: line / 2),
                               cornerWidth: 1.8, cornerHeight: 1.8, transform: nil))
            ctx.strokePath()
            ctx.fill(CGRect(x: display.midX - 0.75, y: display.maxY, width: 1.5, height: 2))
            ctx.addPath(CGPath(roundedRect: CGRect(x: display.midX - 2.4, y: display.maxY + 2, width: 4.8, height: 1.4),
                               cornerWidth: 0.7, cornerHeight: 0.7, transform: nil))
            ctx.fillPath()

            // Clear a gap around the tablet so it sits in front of the display.
            ctx.saveGState()
            ctx.setBlendMode(.clear)
            ctx.addPath(CGPath(roundedRect: tablet.insetBy(dx: -gap, dy: -gap),
                               cornerWidth: 1.8 + gap, cornerHeight: 1.8 + gap, transform: nil))
            ctx.fillPath()
            ctx.restoreGState()

            // The tablet, outlined like the display.
            ctx.addPath(CGPath(roundedRect: tablet.insetBy(dx: line / 2, dy: line / 2),
                               cornerWidth: 1.6, cornerHeight: 1.6, transform: nil))
            ctx.strokePath()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "NicosSideScreen"
        return image
    }
}
