import AppKit
import SwiftUI

extension NSColor {
    convenience init(hex: UInt32, alpha: Double = 1) {
        self.init(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: alpha)
    }
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) { self.init(nsColor: NSColor(hex: hex, alpha: alpha)) }

    /// 라이트·다크 모드에 따라 바뀌는 색 (디자인 가이드 3쪽 팔레트)
    static func pair(_ light: UInt32, _ la: Double = 1, dark: UInt32, _ da: Double = 1) -> Color {
        Color(nsColor: NSColor(name: nil) { ap in
            ap.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? NSColor(hex: dark, alpha: da) : NSColor(hex: light, alpha: la)
        })
    }
}

/// 디자인 가이드의 색. 퍼센트는 불투명도.
enum Palette {
    static let base = Color.pair(0xF9F8FD, 0.94, dark: 0x1D1D2E, 0.945)
    static let baseSolid = Color.pair(0xF9F8FD, dark: 0x1D1D2E)
    static let ink = Color.pair(0x1B1B2B, dark: 0xF7F6FF)
    static let dim = Color.pair(0x626273, dark: 0xB9B9CA)
    static let tint = Color.pair(0x5444CF, dark: 0xC0B7FF)
    static let control = Color.pair(0x6757E7, dark: 0x8573FF)
    static let line = Color.pair(0x21194D, 0.09, dark: 0xEEEAFF, 0.114)
    static let card = Color.pair(0xFFFFFF, 0.77, dark: 0xFFFFFF, 0.047)
    static let chip = Color.pair(0x21194D, 0.055, dark: 0xFFFFFF, 0.07)
    static let hover = Color.pair(0x21194D, 0.04, dark: 0xFFFFFF, 0.047)
    static let edge = Color.pair(0xFFFFFF, 0.81, dark: 0xFFFFFF, 0.19)
    static let ring = Color(hex: 0x242239, alpha: 0.2)
    static let button = Color.pair(0xE7E4FD, dark: 0x4B436D)
    static let disabled = Color.pair(0x706E80, dark: 0xAEACBE)
    static let ready = Color.pair(0x19AB75, dark: 0x47DCAA)
    static let gray = Color.pair(0x8B8B97, dark: 0xA2A2B7)
    static let menu = Color.pair(0xFBFAFF, dark: 0x37364C)
    static let warning = Color(hex: 0xE18B37)
    static let bubble = Color(hex: 0x161534, alpha: 0.55)
}

/// 앱에 넣은 그림. 앱에서는 번들의 Resources에서, 화면 찍기 도구에서는 folder에서 읽는다.
@MainActor
enum Art {
    static var folder: URL?
    /// 못 찾은 그림도 기억해서 매번 다시 찾지 않는다.
    private static var cache: [String: NSImage?] = [:]

    static func image(_ name: String) -> NSImage? {
        if let i = cache[name] { return i }
        var found = folder.flatMap { load(name, from: $0) } ?? Bundle.main.image(forResource: name)
        // 헤더 아이콘(34pt)은 1024px 원본 대신 작게 줄여 메모리에 둔다.
        if name == "CurtainCall", let big = found { found = shrink(big, to: 34) }
        cache[name] = .some(found)
        return found
    }

    private static func shrink(_ img: NSImage, to pt: CGFloat) -> NSImage {
        let small = NSImage(size: NSSize(width: pt, height: pt))
        for scale in [1, 2, 3] as [CGFloat] {
            let px = Int(pt * scale)
            guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                                             hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0) else { continue }
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
            NSGraphicsContext.current?.imageInterpolation = .high
            img.draw(in: NSRect(x: 0, y: 0, width: px, height: px))
            NSGraphicsContext.restoreGraphicsState()
            rep.size = small.size
            small.addRepresentation(rep)
        }
        return small
    }

    /// name.png, name@2x.png, name@3x.png를 한 그림으로 묶는다. PDF면 그대로 읽는다.
    private static func load(_ name: String, from root: URL) -> NSImage? {
        let fm = FileManager.default
        for sub in ["Stage", "Icons", "UI"] {
            let dir = root.appendingPathComponent(sub)
            let pdf = dir.appendingPathComponent(name + ".pdf")
            if fm.fileExists(atPath: pdf.path) { return NSImage(contentsOf: pdf) }
            let one = dir.appendingPathComponent(name + ".png")
            guard let base = NSImage(contentsOf: one) else { continue }
            let img = NSImage(size: base.size)
            for s in ["", "@2x", "@3x"] {
                if let rep = NSImageRep(contentsOf: dir.appendingPathComponent(name + s + ".png")) {
                    rep.size = base.size
                    img.addRepresentation(rep)
                }
            }
            return img
        }
        return nil
    }
}

/// 디자인 가이드의 선 아이콘. 글자 색을 따라 칠해진다.
struct Glyph: View {
    let name: String
    var size: CGFloat
    var body: some View {
        if let i = Art.image(name) {
            Image(nsImage: i).renderingMode(.template).resizable().interpolation(.high).frame(width: size, height: size)
                .accessibilityHidden(true)  // 꾸밈용 아이콘
        } else {
            Color.clear.frame(width: size, height: size)
        }
    }
}
