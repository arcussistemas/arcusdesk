import AppKit
let W: CGFloat = 1200, H: CGFloat = 630
let icone = NSImage(contentsOfFile: "a_mac.png")!
let logo = NSImage(contentsOfFile: "/Users/joaovitorquintanilha/projects/arcuspdv/assets/logo_full_branca.svg")!
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(W), pixelsHigh: Int(H), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let c = { (r: Int, g: Int, b: Int) in NSColor(srgbRed: CGFloat(r)/255, green: CGFloat(g)/255, blue: CGFloat(b)/255, alpha: 1) }
NSGradient(colors: [c(0xE0,0x3E,0x26), c(0xF1,0x61,0x3A), c(0xFF,0x9A,0x6A)], atLocations: [0, 0.5, 1], colorSpace: .sRGB)!.draw(in: NSRect(x: 0, y: 0, width: W, height: H), angle: 90)
NSGradient(colors: [NSColor(white: 1, alpha: 0.22), NSColor(white: 1, alpha: 0)])!.draw(in: NSBezierPath(ovalIn: NSRect(x: -300, y: 250, width: 1100, height: 700)), relativeCenterPosition: .zero)
// ícone grande à direita, com sombra
NSGraphicsContext.saveGraphicsState()
let s = NSShadow(); s.shadowColor = NSColor(srgbRed: 0.4, green: 0.1, blue: 0.03, alpha: 0.45); s.shadowOffset = NSSize(width: 0, height: -24); s.shadowBlurRadius = 50; s.set()
icone.draw(in: NSRect(x: 700, y: 105, width: 440, height: 440))
NSGraphicsContext.restoreGraphicsState()
// textos
func t(_ s: String, _ f: NSFont, _ x: CGFloat, _ y: CGFloat, _ a: CGFloat = 1) { (s as NSString).draw(at: NSPoint(x: x, y: y), withAttributes: [.font: f, .foregroundColor: NSColor(white: 1, alpha: a), .kern: -1.5]) }
let lw: CGFloat = 190; logo.draw(in: NSRect(x: 72, y: 470, width: lw, height: lw*864/1891))
t("ArcusDesk", NSFont.systemFont(ofSize: 108, weight: .heavy), 66, 300)
t("Acesso remoto do suporte Arcus,", NSFont.systemFont(ofSize: 40, weight: .semibold), 72, 236, 0.95)
t("com a sua permissão.", NSFont.systemFont(ofSize: 40, weight: .semibold), 72, 188, 0.95)
t("Windows e Mac  ·  arcusdesk.com.br", NSFont.monospacedSystemFont(ofSize: 26, weight: .medium), 74, 82, 0.9)
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .jpeg, properties: [.compressionFactor: 0.9])!.write(to: URL(fileURLWithPath: "og.jpg"))
