#!/usr/bin/env swift
import AppKit

// Renders the Icon Composer document used by build-app.sh: the "Scroll" mark (output lines
// and an active prompt) over the installer's grid and glow. One artwork per appearance
// (default, dark, tinted); "tinted" is Icon Composer's Mono slot, it also drives Clear.

let output = URL(fileURLWithPath: "build/AppIcon.icon")
let assets = output.appendingPathComponent("Assets", isDirectory: true)
try? FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

/// Draws in the 100-unit, y-down space of the design prototype onto an exact 1024 px canvas.
func render(_ draw: () -> Void) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1024, pixelsHigh: 1024,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let flip = NSAffineTransform()
    flip.translateX(by: 0, yBy: 1024)
    flip.scaleX(by: 10.24, yBy: -10.24)
    flip.concat()
    draw()
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

func mark(lines: NSColor, chevron: NSColor, cursor: NSColor) -> Data {
    render {
        let center = NSAffineTransform()
        center.translateX(by: 2, yBy: 0)
        center.concat()
        lines.setFill()
        for (y, width) in [(27.0, 44.0), (37.0, 30.0), (47.0, 50.0)] {
            NSBezierPath(roundedRect: NSRect(x: 24, y: y, width: width, height: 5), xRadius: 2.5, yRadius: 2.5).fill()
        }
        let prompt = NSBezierPath()
        prompt.move(to: NSPoint(x: 24, y: 59))
        prompt.line(to: NSPoint(x: 32, y: 65))
        prompt.line(to: NSPoint(x: 24, y: 71))
        prompt.lineWidth = 5
        prompt.lineCapStyle = .round
        prompt.lineJoinStyle = .round
        chevron.setStroke()
        prompt.stroke()
        cursor.setFill()
        NSBezierPath(roundedRect: NSRect(x: 37, y: 67, width: 15, height: 5), xRadius: 2.5, yRadius: 2.5).fill()
    }
}

// Same grid colour and glow as scripts/make-installer-art.swift.
func backdrop(grid: NSColor, glow: NSColor) -> Data {
    render {
        NSGradient(colors: [glow, glow.withAlphaComponent(0)])?.draw(
            fromCenter: NSPoint(x: 50, y: 46), radius: 0, toCenter: NSPoint(x: 50, y: 46), radius: 55, options: [])
        let path = NSBezierPath()
        for step in stride(from: 0.0, through: 100.0, by: 10.0) {
            path.move(to: NSPoint(x: step, y: 0)); path.line(to: NSPoint(x: step, y: 100))
            path.move(to: NSPoint(x: 0, y: step)); path.line(to: NSPoint(x: 100, y: step))
        }
        path.lineWidth = 0.45
        grid.setStroke()
        path.stroke()
    }
}

let images: [(String, Data)] = [
    ("mark-light.png", mark(lines: rgb(0x0F1A33, 0.32), chevron: rgb(0x2F6BFF), cursor: rgb(0x12B886))),
    ("mark-dark.png", mark(lines: rgb(0xF3F6FF, 0.32), chevron: rgb(0x7AA2F7), cursor: rgb(0x5EE6C4))),
    ("mark-mono.png", mark(lines: rgb(0xFFFFFF, 0.45), chevron: .white, cursor: .white)),
    ("grid-light.png", backdrop(grid: rgb(0x2F6BFF, 0.08), glow: rgb(0x4C7DFF, 0.14))),
    ("grid-dark.png", backdrop(grid: rgb(0x8FB4FF, 0.09), glow: rgb(0x4C7DFF, 0.32))),
    ("grid-mono.png", backdrop(grid: rgb(0xFFFFFF, 0.10), glow: rgb(0xFFFFFF, 0.12))),
]
for (name, data) in images {
    try data.write(to: assets.appendingPathComponent(name))
}

func layers(_ prefix: String) -> String {
    [("light", "null"), ("dark", "\"dark\""), ("mono", "\"tinted\"")].map { variant, shownIn in
        let specs = ["null", "\"dark\"", "\"tinted\""].map { appearance -> String in
            let hidden = appearance == shownIn ? "false" : "true"
            return appearance == "null" ? "{ \"value\" : \(hidden) }"
                : "{ \"appearance\" : \(appearance), \"value\" : \(hidden) }"
        }
        return """
                {
                  "image-name" : "\(prefix)-\(variant).png",
                  "name" : "\(prefix) \(variant)",
                  "hidden-specializations" : [ \(specs.joined(separator: ", ")) ]
                }
        """
    }.joined(separator: ",\n")
}

// Groups are listed front to back: the mark gets the glass treatment, the grid stays flat.
let icon = """
{
  "fill-specializations" : [
    { "value" : { "linear-gradient" : [ "srgb:1.00000,1.00000,1.00000,1.00000", "srgb:0.90980,0.92941,0.96863,1.00000" ] } },
    { "appearance" : "dark", "value" : { "linear-gradient" : [ "srgb:0.03922,0.06275,0.12549,1.00000", "srgb:0.07451,0.12549,0.22745,1.00000" ] } },
    { "appearance" : "tinted", "value" : "automatic" }
  ],
  "groups" : [
    {
      "name" : "Mark",
      "layers" : [
\(layers("mark"))
      ],
      "shadow" : { "kind" : "neutral", "opacity" : 0.35 },
      "translucency" : { "enabled" : true, "value" : 0.25 }
    },
    {
      "name" : "Grid",
      "layers" : [
\(layers("grid"))
      ],
      "shadow" : { "kind" : "none", "opacity" : 0 },
      "translucency" : { "enabled" : false, "value" : 0 }
    }
  ],
  "supported-platforms" : { "squares" : [ "macOS" ] }
}
"""
try icon.write(to: output.appendingPathComponent("icon.json"), atomically: true, encoding: .utf8)
print("wrote \(output.path)")
