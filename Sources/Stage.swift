import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
    static let velvet = Color(hex: 0xA3263B)
}

/// 작은 무대. closed가 1이면 커튼이 닫히고, light는 무대 위 맥북 화면의 실제 밝기를 따른다.
struct Stage: View, Animatable {
    var closed: Double
    var light: Double
    var laptopSize: Double = 0.43

    var animatableData: AnimatablePair<Double, Double> {
        get { .init(closed, light) }
        set { closed = newValue.first; light = newValue.second }
    }

    var body: some View {
        Canvas { ctx, size in
            Self.draw(&ctx, size, closed: closed, light: light, laptopSize: laptopSize)
        }
        .accessibilityHidden(true)
    }

    static func draw(_ ctx: inout GraphicsContext, _ size: CGSize, closed: Double, light: Double, laptopSize: Double) {
        let w = size.width, h = size.height, floor = h * 0.80
        // 뒷벽과 바닥
        ctx.fill(Path(CGRect(x: 0, y: 0, width: w, height: floor)),
                 with: .linearGradient(.init(colors: [Color(hex: 0x1B0D12), Color(hex: 0x341820)]), startPoint: .zero, endPoint: .init(x: 0, y: floor)))
        ctx.fill(Path(CGRect(x: 0, y: floor, width: w, height: h - floor)),
                 with: .linearGradient(.init(colors: [Color(hex: 0x6B4230), Color(hex: 0x3A2119)]), startPoint: .init(x: 0, y: floor), endPoint: .init(x: 0, y: h)))
        for i in -7...7 {  // 바닥 널
            var p = Path()
            p.move(to: .init(x: w / 2 + CGFloat(i) * w * 0.075, y: floor))
            p.addLine(to: .init(x: w / 2 + CGFloat(i) * w * 0.115, y: h))
            ctx.stroke(p, with: .color(.black.opacity(0.22)), lineWidth: 1)
        }
        laptop(&ctx, w, h, floor, light, laptopSize)
        curtain(&ctx, w, h, closed, mirrored: false)
        curtain(&ctx, w, h, closed, mirrored: true)
        valance(&ctx, w, h)
    }

    private static func laptop(_ ctx: inout GraphicsContext, _ w: CGFloat, _ h: CGFloat, _ floor: CGFloat, _ light: Double, _ scale: Double) {
        let sh = h * scale, sw = sh * 1.54, base = floor + h * 0.055
        let lid = CGRect(x: (w - sw) / 2, y: base - sh, width: sw, height: sh)
        // 화면 빛이 벽과 바닥에 번진다.
        ctx.drawLayer { l in
            l.addFilter(.blur(radius: h * 0.12))
            l.fill(Path(ellipseIn: lid.insetBy(dx: -sw * 0.16, dy: -sh * 0.16)), with: .color(Color(hex: 0xFFC98A).opacity(0.50 * light)))
            l.fill(Path(ellipseIn: CGRect(x: lid.minX, y: base, width: sw, height: h * 0.13)), with: .color(Color(hex: 0xFFC98A).opacity(0.55 * light)))
        }
        ctx.fill(Path(roundedRect: lid, cornerRadius: h * 0.028), with: .color(Color(hex: 0x0D0B0C)))
        let face = lid.insetBy(dx: h * 0.015, dy: h * 0.015)
        let facePath = Path(roundedRect: face, cornerRadius: h * 0.016)
        ctx.fill(facePath, with: .color(Color(hex: 0x1C1618)))
        ctx.drawLayer { l in
            l.clip(to: facePath)
            l.opacity = light
            l.fill(Path(face), with: .linearGradient(.init(colors: [Color(hex: 0xFFF1D6), Color(hex: 0xFFC27A), Color(hex: 0xE9775F)]), startPoint: .init(x: face.midX, y: face.minY), endPoint: .init(x: face.midX, y: face.maxY)))
            var hill = Path()
            hill.move(to: .init(x: face.minX, y: face.maxY))
            hill.addLine(to: .init(x: face.minX, y: face.maxY - face.height * 0.26))
            hill.addCurve(to: .init(x: face.maxX, y: face.maxY - face.height * 0.34),
                          control1: .init(x: face.minX + face.width * 0.35, y: face.maxY - face.height * 0.62),
                          control2: .init(x: face.minX + face.width * 0.60, y: face.maxY - face.height * 0.02))
            hill.addLine(to: .init(x: face.maxX, y: face.maxY))
            l.fill(hill, with: .color(Color(hex: 0xA3263B).opacity(0.75)))
        }
        let nw = sw * 0.13
        ctx.fill(Path(roundedRect: CGRect(x: w / 2 - nw / 2, y: face.minY - 1, width: nw, height: h * 0.022), cornerRadius: h * 0.008), with: .color(Color(hex: 0x0D0B0C)))
        // 본체
        let deck = CGRect(x: lid.minX - sw * 0.09, y: base, width: sw * 1.18, height: h * 0.03)
        ctx.drawLayer { l in
            l.addFilter(.shadow(color: .black.opacity(0.5), radius: h * 0.02, y: h * 0.018))
            l.fill(Path(roundedRect: deck, cornerSize: .init(width: h * 0.015, height: h * 0.015)),
                   with: .linearGradient(.init(colors: [Color(hex: 0xD9D3D0), Color(hex: 0x857D7B)]), startPoint: .init(x: 0, y: deck.minY), endPoint: .init(x: 0, y: deck.maxY)))
        }
        ctx.fill(Path(roundedRect: CGRect(x: w / 2 - sw * 0.09, y: deck.minY, width: sw * 0.18, height: h * 0.010), cornerRadius: h * 0.005), with: .color(Color(hex: 0x6F6765)))
    }

    /// 주름을 하나씩 그린다. 열리면 같은 주름이 좁게 모인다.
    private static func curtain(_ ctx: inout GraphicsContext, _ w: CGFloat, _ h: CGFloat, _ closed: Double, mirrored: Bool) {
        let folds = 8
        let span = w * (0.15 + 0.365 * closed)
        let bottom = h * 0.955
        ctx.drawLayer { l in
            if mirrored { l.translateBy(x: w, y: 0); l.scaleBy(x: -1, y: 1) }
            l.addFilter(.shadow(color: .black.opacity(0.45), radius: h * 0.03, x: h * 0.01, y: h * 0.01))
            l.drawLayer { c in
                let f = span / CGFloat(folds)
                for i in 0..<folds {
                    let x = CGFloat(i) * f
                    let hem = bottom + (i.isMultiple(of: 2) ? 0 : -h * 0.012)
                    var p = Path()
                    p.move(to: .init(x: x - 0.5, y: 0))
                    p.addLine(to: .init(x: x + f + 0.5, y: 0))
                    p.addLine(to: .init(x: x + f + 0.5, y: hem - h * 0.012))
                    p.addQuadCurve(to: .init(x: x - 0.5, y: hem - h * 0.012), control: .init(x: x + f / 2, y: hem + h * 0.022))
                    p.closeSubpath()
                    let peak = i.isMultiple(of: 3) ? Color(hex: 0xC63B50) : Color(hex: 0xB02C42)
                    c.fill(p, with: .linearGradient(.init(stops: [
                        .init(color: Color(hex: 0x4E0D1B), location: 0), .init(color: Color(hex: 0x8C1E32), location: 0.25),
                        .init(color: peak, location: 0.48), .init(color: Color(hex: 0x841B2E), location: 0.74),
                        .init(color: Color(hex: 0x4E0D1B), location: 1)]), startPoint: .init(x: x, y: 0), endPoint: .init(x: x + f, y: 0)))
                }
                // 위는 그늘지고 아래로 갈수록 바닥 빛을 받는다.
                c.blendMode = .sourceAtop
                c.fill(Path(CGRect(x: 0, y: 0, width: span + 1, height: h)),
                       with: .linearGradient(.init(colors: [.black.opacity(0.50), .black.opacity(0.05), .black.opacity(0.22)]), startPoint: .zero, endPoint: .init(x: 0, y: h)))
            }
        }
    }

    private static func valance(_ ctx: inout GraphicsContext, _ w: CGFloat, _ h: CGFloat) {
        let n = 5, sw = w / CGFloat(n), top = h * 0.10, drop = h * 0.085
        var p = Path(), trim = Path()
        p.move(to: .zero); p.addLine(to: .init(x: 0, y: top)); trim.move(to: .init(x: 0, y: top))
        for i in 0..<n {
            let end = CGPoint(x: CGFloat(i + 1) * sw, y: top), c = CGPoint(x: (CGFloat(i) + 0.5) * sw, y: top + drop * 2)
            p.addQuadCurve(to: end, control: c); trim.addQuadCurve(to: end, control: c)
        }
        p.addLine(to: .init(x: w, y: 0)); p.closeSubpath()
        ctx.drawLayer { l in
            l.addFilter(.shadow(color: .black.opacity(0.5), radius: h * 0.025, y: h * 0.018))
            l.fill(p, with: .linearGradient(.init(colors: [Color(hex: 0x6A1426), Color(hex: 0xB02C42)]), startPoint: .zero, endPoint: .init(x: 0, y: top + drop)))
        }
        ctx.stroke(trim, with: .color(Color(hex: 0xE2B266)), lineWidth: max(1.5, h * 0.011))
    }
}
