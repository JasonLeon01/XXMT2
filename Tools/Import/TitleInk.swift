import AppKit
import CoreText

// Bake the two localized captions into transparent 1x textures. No system font fallback.
let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let source = root.appendingPathComponent("Tools/Import/Fonts/MaShanZheng-Title.ttf")
let font = CTFontCreateWithGraphicsFont(CGFont(CGDataProvider(url: source as CFURL)!)!, 29, nil, nil)
for (key, label) in [("LoadInk", "读档"), ("SettingsInk", "设置")] {
    let shape = CGMutablePath()
    for (index, char) in label.utf16.enumerated() {
        var value = char
        var glyph = CGGlyph()
        precondition(CTFontGetGlyphsForCharacters(font, &value, &glyph, 1))
        let outline = CTFontCreatePathForGlyph(font, glyph, nil)!
        let bounds = outline.boundingBoxOfPath
        let sx = 26 / bounds.width
        let sy = 22 / bounds.height
        shape.addPath(outline, transform: CGAffineTransform(a: sx, b: 0, c: 0, d: sy,
                tx: CGFloat(35 + 31 * index) - sx * bounds.minX, ty: 5 - sy * bounds.minY))
    }
    let pixels = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 128, pixelsHigh: 32,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let context = NSGraphicsContext(bitmapImageRep: pixels)!.cgContext
    context.setFillColor(CGColor(gray: 1, alpha: 1))
    context.setStrokeColor(CGColor(gray: 1, alpha: 1))
    context.setLineWidth(0.62)
    context.setLineJoin(.round)
    context.addPath(shape)
    context.drawPath(using: .fillStroke)
    try pixels.representation(using: .png, properties: [:])!.write(to: root.appendingPathComponent("Assets/System/XX2/\(key).png"))
}
