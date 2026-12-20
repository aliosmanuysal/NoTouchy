// Draws the NoTouchy app icon (1024×1024 PNG).
// Usage: swift scripts/IconArt.swift <output.png>
import AppKit

let size: CGFloat = 1024
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon-1024.png"

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

// Tile (Apple's grid: 824pt body inside a 1024 canvas).
let body = NSRect(x: 100, y: 100, width: 824, height: 824)
let tile = NSBezierPath(roundedRect: body, xRadius: 186, yRadius: 186)

NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow()
shadow.shadowColor = color(0x000000, 0.35)
shadow.shadowBlurRadius = 28
shadow.shadowOffset = NSSize(width: 0, height: -14)
shadow.set()
color(0x1A0F3A).setFill()
tile.fill()
NSGraphicsContext.restoreGraphicsState()

NSGraphicsContext.saveGraphicsState()
tile.addClip()
NSGradient(colors: [color(0x2FE0FF), color(0x8E5CF6), color(0xFF4FD8)])!.draw(in: tile, angle: -50)
// soft glow top-left
let glow = NSGradient(colors: [color(0xFFFFFF, 0.35), color(0xFFFFFF, 0)])!
glow.draw(fromCenter: NSPoint(x: 280, y: 800), radius: 0, toCenter: NSPoint(x: 280, y: 800), radius: 520, options: [])
NSGraphicsContext.restoreGraphicsState()

// Keycap, slightly tilted.
ctx.saveGState()
ctx.translateBy(x: 470, y: 470)
ctx.rotate(by: 8 * .pi / 180)
let capBase = NSBezierPath(roundedRect: NSRect(x: -230, y: -250, width: 460, height: 460), xRadius: 96, yRadius: 96)
let capTop = NSBezierPath(roundedRect: NSRect(x: -200, y: -190, width: 400, height: 380), xRadius: 78, yRadius: 78)

NSGraphicsContext.saveGraphicsState()
let capShadow = NSShadow()
capShadow.shadowColor = color(0x2A0B5C, 0.45)
capShadow.shadowBlurRadius = 40
capShadow.shadowOffset = NSSize(width: 0, height: -24)
capShadow.set()
color(0xD9DCF0).setFill()
capBase.fill()
NSGraphicsContext.restoreGraphicsState()

NSGradient(colors: [color(0xFFFFFF), color(0xEEF0FA)])!.draw(in: capTop, angle: -90)

// Sparkles on the keycap.
if let symbol = NSImage(systemSymbolName: "sparkles", accessibilityDescription: nil)?
    .withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 230, weight: .bold)
        .applying(NSImage.SymbolConfiguration(paletteColors: [color(0x7C4DF0)]))) {
    let s = symbol.size
    symbol.draw(in: NSRect(x: -s.width / 2, y: -s.height / 2, width: s.width, height: s.height))
}
ctx.restoreGState()

// Bubbles.
func bubble(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
    let rect = NSRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
    let circle = NSBezierPath(ovalIn: rect)
    color(0xFFFFFF, 0.22).setFill()
    circle.fill()
    color(0xFFFFFF, 0.9).setStroke()
    circle.lineWidth = max(6, r * 0.09)
    circle.stroke()
    let shine = NSBezierPath()
    shine.appendArc(withCenter: NSPoint(x: x, y: y), radius: r * 0.62, startAngle: 110, endAngle: 160)
    shine.lineWidth = max(6, r * 0.12)
    shine.lineCapStyle = .round
    color(0xFFFFFF, 0.95).setStroke()
    shine.stroke()
}
bubble(735, 740, 92)
bubble(812, 590, 52)
bubble(640, 845, 36)
bubble(250, 255, 40)

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("✓ \(out)")
