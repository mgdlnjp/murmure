// Generates the Murmure app icon (1024×1024 PNG): an orange squircle
// with a soft waveform. Usage: swift Scripts/make_icon.swift <out.png>
import AppKit

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon_1024.png"
let size: CGFloat = 1024

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size), pixelsHigh: Int(size),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

// macOS icon grid: 824 px body centred in 1024 with ~185 px corner radius.
let inset: CGFloat = 100
let body = NSRect(x: inset, y: inset, width: size - 2 * inset, height: size - 2 * inset)
let squircle = NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185)

NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow()
shadow.shadowColor = NSColor.black.withAlphaComponent(0.25)
shadow.shadowBlurRadius = 24
shadow.shadowOffset = NSSize(width: 0, height: -10)
shadow.set()
NSColor.black.setFill()
squircle.fill()
NSGraphicsContext.restoreGraphicsState()

let gradient = NSGradient(colors: [
    NSColor(calibratedRed: 0.99, green: 0.60, blue: 0.24, alpha: 1),
    NSColor(calibratedRed: 0.89, green: 0.30, blue: 0.05, alpha: 1),
])!
gradient.draw(in: squircle, angle: -60)

// Soft waveform: three overlapping sine waves fading out at both ends, like a whisper.
func wave(frequency: CGFloat, phase: CGFloat, amplitude: CGFloat) -> NSBezierPath {
    let path = NSBezierPath()
    let left = size * 0.20, right = size * 0.80
    let steps = 240
    for i in 0...steps {
        let t = CGFloat(i) / CGFloat(steps)                    // 0…1 across the wave
        let envelope = exp(-pow((t - 0.5) / 0.30, 2))          // gaussian taper
        let y = size / 2 + amplitude * envelope * sin(2 * .pi * frequency * t + phase)
        let point = NSPoint(x: left + (right - left) * t, y: y)
        i == 0 ? path.move(to: point) : path.line(to: point)
    }
    path.lineCapStyle = .round
    path.lineJoinStyle = .round
    return path
}

let layers: [(frequency: CGFloat, phase: CGFloat, amplitude: CGFloat, width: CGFloat, alpha: CGFloat)] = [
    (3.6, 2.0, 200, 18, 0.30),
    (2.4, 1.0, 180, 22, 0.50),
    (3.0, 0.0, 255, 38, 1.00),
]
for layer in layers {
    NSColor.white.withAlphaComponent(layer.alpha).setStroke()
    let path = wave(frequency: layer.frequency, phase: layer.phase, amplitude: layer.amplitude)
    path.lineWidth = layer.width
    path.stroke()
}

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("Icône écrite : \(out)")
