#!/usr/bin/env swift
import AppKit

// Renders the Icon Composer document used by build-app.sh: one artwork per
// appearance (default, dark, tinted), the fill is provided by the icon system.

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
        "light.png",
        NSColor(srgbRed: 0.93, green: 0.95, blue: 1.0, alpha: 1),
        NSColor(srgbRed: 0.36, green: 0.55, blue: 1.0, alpha: 1),
        NSColor(srgbRed: 0.31, green: 0.85, blue: 0.72, alpha: 1)
    ),
    (
        "dark.png",
        NSColor.white,
        NSColor(srgbRed: 0.50, green: 0.66, blue: 1.0, alpha: 1),
        NSColor(srgbRed: 0.40, green: 0.90, blue: 0.78, alpha: 1)
    ),
    (
        "tinted.png",
        NSColor.white,
        NSColor.white,
        NSColor.white
    )
]

for (name, ink, chevron, dots) in variants {
    try render(ink: ink, chevron: chevron, dots: dots)
        .write(to: assets.appendingPathComponent(name))
}

let icon = """
{
  "fill-specializations" : [
    {
      "value" : {
        "linear-gradient" : [
          "display-p3:0.04300,0.07100,0.12500,1.00000",
          "display-p3:0.07100,0.13700,0.24700,1.00000"
        ]
      }
    },
    {
      "appearance" : "dark",
      "value" : {
        "linear-gradient" : [
          "display-p3:0.01600,0.02700,0.05000,1.00000",
          "display-p3:0.03500,0.07000,0.13000,1.00000"
        ]
      }
    },
    {
      "appearance" : "tinted",
      "value" : "automatic"
    }
  ],
  "groups" : [
    {
      "layers" : [
        {
          "image-name" : "light.png",
          "name" : "Light artwork",
          "position" : { "scale" : 0.74, "translation-in-points" : [0, 0] },
          "opacity-specializations" : [
            { "value" : 1 },
            { "appearance" : "dark", "value" : 0 },
            { "appearance" : "tinted", "value" : 0 }
          ]
        },
        {
          "image-name" : "dark.png",
          "name" : "Dark artwork",
          "position" : { "scale" : 0.74, "translation-in-points" : [0, 0] },
          "opacity-specializations" : [
            { "value" : 0 },
            { "appearance" : "dark", "value" : 1 },
            { "appearance" : "tinted", "value" : 0 }
          ]
        },
        {
          "image-name" : "tinted.png",
          "name" : "Tinted artwork",
          "position" : { "scale" : 0.74, "translation-in-points" : [0, 0] },
          "opacity-specializations" : [
            { "value" : 0 },
            { "appearance" : "dark", "value" : 0 },
            { "appearance" : "tinted", "value" : 1 }
          ]
        }
      ],
      "shadow" : { "kind" : "none", "opacity" : 0 },
      "translucency" : { "enabled" : true, "value" : 0.35 }
    }
  ],
  "supported-platforms" : { "squares" : [ "macOS" ] }
}
"""
try icon.write(to: output.appendingPathComponent("icon.json"), atomically: true, encoding: .utf8)
print("wrote \(output.path)")
