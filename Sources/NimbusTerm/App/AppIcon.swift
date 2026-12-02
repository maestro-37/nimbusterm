import AppKit

/// The bundle icon is one static file, so the Dock icon is redrawn to follow the
/// system appearance and accent colour.
enum AppIcon {
    private static var appearanceObservation: NSKeyValueObservation?
    private static var installed = false

    static func install() {
        guard !installed else { return }
        installed = true

        if ProcessInfo.processInfo.environment["NIMBUS_ICON_DUMP"] == "1" {
            dump()
        }

        apply()
        appearanceObservation = NSApp.observe(\.effectiveAppearance, options: [.new]) { _, _ in
            DispatchQueue.main.async { apply() }
        }
        DistributedNotificationCenter.default().addObserver(
            forName: NSNotification.Name("AppleColorPreferencesChangedNotification"),
            object: nil,
            queue: .main
        ) { _ in
            apply()
        }
        NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { _ in
            apply()
        }
    }

    static func apply() {
        let dark = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        NSApp.applicationIconImage = render(dark: dark)
    }

    static func render(dark: Bool) -> NSImage {
        let size: CGFloat = 1024
        let image = NSImage(size: NSSize(width: size, height: size))
        image.lockFocus()

        let accent = NSColor.controlAccentColor
        let background = NSRect(x: 36, y: 36, width: size - 72, height: size - 72)
        let backgroundPath = NSBezierPath(roundedRect: background, xRadius: 210, yRadius: 210)
        let colors: [NSColor] = dark
            ? [
                NSColor(srgbRed: 0.05, green: 0.07, blue: 0.12, alpha: 1),
                NSColor(srgbRed: 0.08, green: 0.14, blue: 0.26, alpha: 1)
            ]
            : [
                NSColor(srgbRed: 0.98, green: 0.99, blue: 1.0, alpha: 1),
                NSColor(srgbRed: 0.89, green: 0.93, blue: 0.98, alpha: 1)
            ]
        NSGradient(colors: colors)?.draw(in: backgroundPath, angle: -60)

        (dark
            ? NSColor(srgbRed: 0.10, green: 0.18, blue: 0.32, alpha: 0.9)
            : NSColor(srgbRed: 0.72, green: 0.79, blue: 0.89, alpha: 0.9)
        ).setStroke()
        backgroundPath.lineWidth = 8
        backgroundPath.stroke()

        (dark
            ? NSColor(srgbRed: 0.24, green: 0.38, blue: 0.62, alpha: 0.18)
            : NSColor(srgbRed: 0.45, green: 0.58, blue: 0.75, alpha: 0.16)
        ).setStroke()
        for index in 0..<7 {
            let y = 180 + CGFloat(index) * 105
            let line = NSBezierPath()
            line.move(to: NSPoint(x: 130, y: y))
            line.line(to: NSPoint(x: 894, y: y))
            line.lineWidth = 2
            line.stroke()
        }

        let mark = dark ? NSColor(srgbRed: 0.90, green: 0.94, blue: 1.0, alpha: 1) : NSColor(srgbRed: 0.08, green: 0.13, blue: 0.22, alpha: 1)

        accent.setStroke()
        let chevron = NSBezierPath()
        chevron.move(to: NSPoint(x: 250, y: 620))
        chevron.line(to: NSPoint(x: 390, y: 512))
        chevron.line(to: NSPoint(x: 250, y: 404))
        chevron.lineWidth = 58
        chevron.lineCapStyle = .round
        chevron.lineJoinStyle = .round
        chevron.stroke()

        mark.setStroke()
        let cursor = NSBezierPath()
        cursor.move(to: NSPoint(x: 450, y: 396))
        cursor.line(to: NSPoint(x: 700, y: 396))
        cursor.lineWidth = 58
        cursor.lineCapStyle = .round
        cursor.stroke()

        (dark
            ? NSColor(srgbRed: 0.36, green: 0.86, blue: 0.75, alpha: 1)
            : NSColor(srgbRed: 0.10, green: 0.63, blue: 0.55, alpha: 1)
        ).setFill()
        for point in [NSPoint(x: 742, y: 690), NSPoint(x: 820, y: 600), NSPoint(x: 742, y: 510)] {
            let circle = NSBezierPath(ovalIn: NSRect(x: point.x - 16, y: point.y - 16, width: 32, height: 32))
            circle.fill()
        }

        image.unlockFocus()
        return image
    }

    private static func dump() {
        for (name, dark) in [("light", false), ("dark", true)] {
            guard let tiff = render(dark: dark).tiffRepresentation,
                  let rep = NSBitmapImageRep(data: tiff),
                  let png = rep.representation(using: .png, properties: [:]) else { continue }
            try? png.write(to: URL(fileURLWithPath: "/tmp/nimbus-icon-\(name).png"))
        }
    }
}
