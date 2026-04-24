import AppKit

let fileManager = FileManager.default
let scriptURL = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
let projectURL = scriptURL.deletingLastPathComponent()
let iconsetURL = projectURL.appendingPathComponent("build/Icon.iconset", isDirectory: true)

try? fileManager.removeItem(at: iconsetURL)
try fileManager.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

let sizes: [(String, CGFloat)] = [
    ("icon_16x16.png", 16), ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32), ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128), ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256), ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512), ("icon_512x512@2x.png", 1024)
]

for (name, size) in sizes {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()

    let rect = NSRect(x: 0, y: 0, width: size, height: size)
    NSColor.clear.setFill()
    rect.fill()

    let outer = NSBezierPath(roundedRect: rect.insetBy(dx: size * 0.06, dy: size * 0.06), xRadius: size * 0.24, yRadius: size * 0.24)
    let outerGradient = NSGradient(colors: [
        NSColor(calibratedRed: 0.95, green: 0.98, blue: 1.0, alpha: 1),
        NSColor(calibratedRed: 0.83, green: 0.9, blue: 1.0, alpha: 1)
    ])!
    outerGradient.draw(in: outer, angle: -50)

    NSColor.white.withAlphaComponent(0.55).setStroke()
    outer.lineWidth = max(1, size * 0.02)
    outer.stroke()

    let coreRect = rect.insetBy(dx: size * 0.22, dy: size * 0.22)
    let core = NSBezierPath(roundedRect: coreRect, xRadius: size * 0.16, yRadius: size * 0.16)
    let coreGradient = NSGradient(colors: [
        NSColor(calibratedRed: 1.0, green: 1.0, blue: 1.0, alpha: 0.95),
        NSColor(calibratedRed: 0.9, green: 0.96, blue: 1.0, alpha: 0.82)
    ])!
    coreGradient.draw(in: core, angle: -90)

    NSColor(calibratedRed: 0.1, green: 0.17, blue: 0.25, alpha: 0.85).setStroke()
    core.lineWidth = max(1, size * 0.015)
    core.stroke()

    let center = CGPoint(x: size * 0.5, y: size * 0.5)
    let points = [
        CGPoint(x: size * 0.34, y: size * 0.68),
        CGPoint(x: size * 0.68, y: size * 0.64),
        CGPoint(x: size * 0.3, y: size * 0.34),
        CGPoint(x: size * 0.68, y: size * 0.3)
    ]

    NSColor(calibratedRed: 0.16, green: 0.24, blue: 0.34, alpha: 0.45).setStroke()
    for point in points {
        let path = NSBezierPath()
        path.move(to: center)
        path.line(to: point)
        path.lineWidth = max(1.6, size * 0.022)
        path.lineCapStyle = .round
        path.stroke()
    }

    let nodeColors = [
        NSColor(calibratedRed: 0.5, green: 0.91, blue: 1.0, alpha: 1),
        NSColor(calibratedRed: 0.69, green: 0.63, blue: 1.0, alpha: 1),
        NSColor(calibratedRed: 1.0, green: 0.78, blue: 0.5, alpha: 1),
        NSColor(calibratedRed: 0.54, green: 1.0, blue: 0.71, alpha: 1)
    ]

    for (index, point) in points.enumerated() {
        let circleRect = NSRect(x: point.x - size * 0.06, y: point.y - size * 0.06, width: size * 0.12, height: size * 0.12)
        let circle = NSBezierPath(ovalIn: circleRect)
        nodeColors[index].setFill()
        circle.fill()
    }

    let centerRect = NSRect(x: center.x - size * 0.08, y: center.y - size * 0.08, width: size * 0.16, height: size * 0.16)
    let centerCircle = NSBezierPath(ovalIn: centerRect)
    NSColor(calibratedRed: 0.11, green: 0.18, blue: 0.28, alpha: 0.95).setFill()
    centerCircle.fill()

    image.unlockFocus()

    guard let tiff = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let png = bitmap.representation(using: .png, properties: [:]) else {
        continue
    }

    try png.write(to: iconsetURL.appendingPathComponent(name))
}
