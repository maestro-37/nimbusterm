#!/usr/bin/env swift
import AppKit

// Renders the Icon Composer document used by build-app.sh: one artwork per
// appearance (default, dark, tinted), the fill is provided by the icon system.

let output = URL(fileURLWithPath: "build/AppIcon.icon")
try? FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
let assets = output.appendingPathComponent("Assets", isDirectory: true)
try? FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)

func render(ink: NSColor, chevron: NSColor, dots: NSColor, grid: NSColor) -> Data {
    let size: CGFloat = 1024
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    NSColor.clear.setFill()
    NSRect(x: 0, y: 0, width: size, height: size).fill()

    grid.setStroke()
    for index in 0..<7 {
        let y = 180 + CGFloat(index) * 105
        let line = NSBezierPath()
        line.move(to: NSPoint(x: 130, y: y))
        line.line(to: NSPoint(x: 894, y: y))
        line.lineWidth = 2
        line.stroke()
    }

    chevron.setStroke()
    let path = NSBezierPath()
    path.move(to: NSPoint(x: 250, y: 620))
    path.line(to: NSPoint(x: 390, y: 512))
    path.line(to: NSPoint(x: 250, y: 404))
    path.lineWidth = 58
    path.lineCapStyle = .round
    path.lineJoinStyle = .round
    path.stroke()

    ink.setStroke()
    let cursor = NSBezierPath()
    cursor.move(to: NSPoint(x: 450, y: 396))
    cursor.line(to: NSPoint(x: 700, y: 396))
    cursor.lineWidth = 58
    cursor.lineCapStyle = .round
    cursor.stroke()

    dots.setFill()
    for point in [NSPoint(x: 742, y: 690), NSPoint(x: 820, y: 600), NSPoint(x: 742, y: 510)] {
        NSBezierPath(ovalIn: NSRect(x: point.x - 16, y: point.y - 16, width: 32, height: 32)).fill()
    }

    image.unlockFocus()
    let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
    return rep.representation(using: .png, properties: [:])!
}

let variants: [(String, NSColor, NSColor, NSColor, NSColor)] = [
    (
        "light.png",
        NSColor(srgbRed: 0.08, green: 0.13, blue: 0.22, alpha: 1),
        NSColor(srgbRed: 0.30, green: 0.50, blue: 0.95, alpha: 1),
        NSColor(srgbRed: 0.10, green: 0.63, blue: 0.55, alpha: 1),
        NSColor(srgbRed: 0.35, green: 0.45, blue: 0.60, alpha: 0.16)
    ),
    (
        "dark.png",
        NSColor(srgbRed: 0.92, green: 0.95, blue: 1.0, alpha: 1),
        NSColor(srgbRed: 0.44, green: 0.64, blue: 1.0, alpha: 1),
        NSColor(srgbRed: 0.36, green: 0.86, blue: 0.75, alpha: 1),
        NSColor(srgbRed: 0.55, green: 0.70, blue: 0.95, alpha: 0.18)
    ),
    (
        "tinted.png",
        NSColor.white,
        NSColor.white,
        NSColor.white,
        NSColor(white: 1, alpha: 0.10)
    )
]

for (name, ink, chevron, dots, grid) in variants {
    try render(ink: ink, chevron: chevron, dots: dots, grid: grid)
        .write(to: assets.appendingPathComponent(name))
}

let icon = """
{
  "fill-specializations" : [
    {
      "value" : {
        "linear-gradient" : [
          "display-p3:0.98000,0.99000,1.00000,1.00000",
          "display-p3:0.89000,0.93000,0.98000,1.00000"
        ]
      }
    },
    {
      "appearance" : "dark",
      "value" : {
        "linear-gradient" : [
          "display-p3:0.05000,0.07000,0.12000,1.00000",
          "display-p3:0.08000,0.14000,0.26000,1.00000"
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
          "position" : { "scale" : 1, "translation-in-points" : [0, 0] },
          "opacity-specializations" : [
            { "value" : 1 },
            { "appearance" : "dark", "value" : 0 },
            { "appearance" : "tinted", "value" : 0 }
          ]
        },
        {
          "image-name" : "dark.png",
          "name" : "Dark artwork",
          "position" : { "scale" : 1, "translation-in-points" : [0, 0] },
          "opacity-specializations" : [
            { "value" : 0 },
            { "appearance" : "dark", "value" : 1 },
            { "appearance" : "tinted", "value" : 0 }
          ]
        },
        {
          "image-name" : "tinted.png",
          "name" : "Tinted artwork",
          "position" : { "scale" : 1, "translation-in-points" : [0, 0] },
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
