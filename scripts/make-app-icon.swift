#!/usr/bin/env swift
import AppKit

// Renders the Icon Composer document used by build-app.sh: one artwork per
// appearance (default, dark, clear, tinted), the fill is provided by the icon system.

let output = URL(fileURLWithPath: "build/AppIcon.icon")
try? FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
let assets = output.appendingPathComponent("Assets", isDirectory: true)
try? FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)

func render(ink: NSColor, chevron: NSColor, dots: NSColor) -> Data {
    let size: CGFloat = 1024
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    NSColor.clear.setFill()
    NSRect(x: 0, y: 0, width: size, height: size).fill()

    chevron.setStroke()
    let path = NSBezierPath()
    path.move(to: NSPoint(x: 250, y: 600))
    path.line(to: NSPoint(x: 390, y: 512))
    path.line(to: NSPoint(x: 250, y: 424))
    path.lineWidth = 64
    path.lineCapStyle = .round
    path.lineJoinStyle = .round
    path.stroke()

    ink.setStroke()
    let cursor = NSBezierPath()
    cursor.move(to: NSPoint(x: 430, y: 424))
    cursor.line(to: NSPoint(x: 670, y: 424))
    cursor.lineWidth = 64
    cursor.lineCapStyle = .round
    cursor.stroke()

    dots.setFill()
    for point in [NSPoint(x: 790, y: 600), NSPoint(x: 790, y: 512), NSPoint(x: 790, y: 424)] {
        NSBezierPath(ovalIn: NSRect(x: point.x - 18, y: point.y - 18, width: 36, height: 36)).fill()
    }

    image.unlockFocus()
    let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
    return rep.representation(using: .png, properties: [:])!
}

let variants: [(String, NSColor, NSColor, NSColor)] = [
    (
        // Default: white tile, dark ink so it reads on the light fill.
        "light.png",
        NSColor(srgbRed: 0.11, green: 0.15, blue: 0.27, alpha: 1),
        NSColor(srgbRed: 0.23, green: 0.44, blue: 0.96, alpha: 1),
        NSColor(srgbRed: 0.07, green: 0.70, blue: 0.58, alpha: 1)
    ),
    (
        "dark.png",
        NSColor.white,
        NSColor(srgbRed: 0.50, green: 0.66, blue: 1.0, alpha: 1),
        NSColor(srgbRed: 0.40, green: 0.90, blue: 0.78, alpha: 1)
    ),
    (
        // "tinted" is Icon Composer's Mono slot: the system renders both Clear and Tinted from it.
        "mono.png",
        NSColor.white,
        NSColor.white,
        NSColor.white
    )
]

for (name, ink, chevron, dots) in variants {
    try render(ink: ink, chevron: chevron, dots: dots)
        .write(to: assets.appendingPathComponent(name))
}

func layer(_ image: String, _ name: String, shownIn appearances: [String?]) -> String {
    let all: [String?] = [nil, "dark", "tinted"]
    let specs = all.map { appearance -> String in
        let hidden = appearances.contains(where: { $0 == appearance }) ? "false" : "true"
        return appearance.map { "{ \"appearance\" : \"\($0)\", \"value\" : \(hidden) }" } ?? "{ \"value\" : \(hidden) }"
    }
    return """
        {
          "image-name" : "\(image)",
          "name" : "\(name)",
          "position" : { "scale" : 0.74, "translation-in-points" : [0, 0] },
          "hidden-specializations" : [ \(specs.joined(separator: ", ")) ]
        }
    """
}

let layers = [
    layer("light.png", "Light artwork", shownIn: [nil]),
    layer("dark.png", "Dark artwork", shownIn: ["dark"]),
    layer("mono.png", "Mono artwork", shownIn: ["tinted"])
].joined(separator: ",\n")

let icon = """
{
  "fill-specializations" : [
    {
      "value" : {
        "linear-gradient" : [
          "display-p3:1.00000,1.00000,1.00000,1.00000",
          "display-p3:0.88000,0.91500,0.97500,1.00000"
        ]
      }
    },
    {
      "appearance" : "dark",
      "value" : {
        "linear-gradient" : [
          "display-p3:0.04300,0.07100,0.12500,1.00000",
          "display-p3:0.07100,0.13700,0.24700,1.00000"
        ]
      }
    },
    { "appearance" : "tinted", "value" : "automatic" }
  ],
  "groups" : [
    {
      "layers" : [
\(layers)
      ],
      "shadow" : { "kind" : "neutral", "opacity" : 0.35 },
      "translucency" : { "enabled" : true, "value" : 0.35 }
    }
  ],
  "supported-platforms" : { "squares" : [ "macOS" ] }
}
"""
try icon.write(to: output.appendingPathComponent("icon.json"), atomically: true, encoding: .utf8)
print("wrote \(output.path)")
