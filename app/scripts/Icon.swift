import AppKit

let directory = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

func render(_ pixels: Int) -> Data {
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
    let scale = CGFloat(pixels) / 1024
    NSGraphicsContext.current!.cgContext.scaleBy(x: scale, y: scale)
    let tile = NSBezierPath(roundedRect: NSRect(x: 96, y: 96, width: 832, height: 832),
                            xRadius: 190, yRadius: 190)
    let indigo = NSColor(srgbRed: 0.22, green: 0.15, blue: 0.72, alpha: 1)
    let sky = NSColor(srgbRed: 0.26, green: 0.71, blue: 1, alpha: 1)
    NSGradient(starting: indigo, ending: sky)!.draw(in: tile, angle: 68)
    NSColor.white.set()
    NSBezierPath(roundedRect: NSRect(x: 342, y: 246, width: 340, height: 532),
                 xRadius: 170, yRadius: 170).fill()
    indigo.set()
    NSBezierPath(roundedRect: NSRect(x: 472, y: 516, width: 80, height: 166),
                 xRadius: 40, yRadius: 40).fill()
    NSColor.white.setStroke()
    for direction: CGFloat in [-1, 1] {
        let x = 512 - 260 * direction
        let tip = NSPoint(x: x, y: 512 + 112 * direction)
        let arrow = NSBezierPath()
        arrow.move(to: NSPoint(x: x, y: 512 - 112 * direction))
        arrow.line(to: tip)
        arrow.move(to: NSPoint(x: x - 50, y: tip.y - 52 * direction))
        arrow.line(to: tip)
        arrow.line(to: NSPoint(x: x + 50, y: tip.y - 52 * direction))
        arrow.lineWidth = 42
        arrow.lineCapStyle = .round
        arrow.lineJoinStyle = .round
        arrow.stroke()
    }
    return bitmap.representation(using: .png, properties: [:])!
}

for size in [16, 32, 128, 256, 512] {
    for scale in 1...2 {
        let suffix = scale == 2 ? "@2x" : ""
        let name = "icon_\(size)x\(size)\(suffix).png"
        try render(size * scale).write(to: directory.appendingPathComponent(name))
    }
}
