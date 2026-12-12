// Generates placeholder trial images: drug0-10.png and money0-10.png.
// Usage: swift tools/make_placeholder_images.swift [output-folder]   (default: images)
// Size matches the trial window's image views (450x350 points).

import AppKit

let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "images"
try FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)

let width = 450, height = 350
let options: [(prefix: String, label: String, color: NSColor)] = [
    ("drug", "DRUG", NSColor(calibratedRed: 0.80, green: 0.25, blue: 0.25, alpha: 1)),
    ("money", "MONEY", NSColor(calibratedRed: 0.20, green: 0.55, blue: 0.30, alpha: 1)),
]

for option in options {
    for n in 0...10 {
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height,
                                   bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                   colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

        let bounds = NSRect(x: 0, y: 0, width: width, height: height)
        option.color.setFill()
        bounds.fill()
        NSColor.white.setStroke()
        let border = NSBezierPath(rect: bounds.insetBy(dx: 6, dy: 6))
        border.lineWidth = 4
        border.stroke()

        let text = "\(option.label) \(n)" as NSString
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.boldSystemFont(ofSize: 64),
            .foregroundColor: NSColor.white,
        ]
        let size = text.size(withAttributes: attrs)
        text.draw(at: NSPoint(x: (CGFloat(width) - size.width) / 2,
                              y: (CGFloat(height) - size.height) / 2), withAttributes: attrs)

        NSGraphicsContext.restoreGraphicsState()
        let path = "\(outDir)/\(option.prefix)\(n).png"
        try rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
        print(path)
    }
}
