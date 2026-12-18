import SwiftUI

/// 커튼 무대 (322 × 129pt). 노을(Horizon) 위에 커튼(Drape) 두 장, 그 위에 달(Moonlight)과 질감을 쌓는다.
/// shut이 0이면 열림, 1이면 닫힘. 디자인 가이드 README의 좌표를 그대로 따른다.
struct Stage: View, Animatable {
    var shut: Double
    /// 꺼짐·화면 없음·지원 안 됨일 때 노을을 어둡고 흐리게
    var muted: Bool = false
    /// 달과 별. 닫힐 때 0.38초 뒤 0.55초 동안 나타나고, 열릴 때 0.18초 동안 먼저 사라진다.
    var night: Bool = false
    var reduceMotion: Bool = false

    var animatableData: Double {
        get { shut }
        set { shut = newValue }
    }

    var body: some View {
        GeometryReader { g in
            let w = g.size.width, h = g.size.height
            // 한 장의 폭은 무대의 50.16%(161pt + 겹침 0.5pt). 열리면 47%로 줄어든다.
            let wing = w * 0.5016, scale = 0.47 + 0.53 * shut
            ZStack(alignment: .topLeading) {
                picture("Horizon", w, h)
                    .saturation(muted ? 0.4 : 1)
                    .colorMultiply(Color(white: muted ? 0.72 : 1))
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.45), value: muted)
                drape(wing, h)
                    .scaleEffect(x: scale, y: 1, anchor: .leading)
                // 오른쪽은 같은 그림을 좌우로 뒤집고 오른쪽 끝을 고정한다.
                drape(wing, h)
                    .scaleEffect(x: -1, y: 1)
                    .scaleEffect(x: scale, y: 1, anchor: .trailing)
                    .offset(x: w - wing)
                picture("Moonlight", w, h)
                    .opacity(night ? 1 : 0)
                    .animation(reduceMotion ? nil : night ? .easeInOut(duration: 0.55).delay(0.38) : .easeInOut(duration: 0.18), value: night)
                if let grain = Art.image("Grain") {
                    Image(nsImage: grain).resizable(resizingMode: .tile).frame(width: w, height: h).opacity(0.06)
                }
            }
            .frame(width: w, height: h, alignment: .topLeading)
        }
        .background(Color(hex: 0x19194C))
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .accessibilityHidden(true)
    }

    @ViewBuilder private func picture(_ name: String, _ w: CGFloat, _ h: CGFloat) -> some View {
        if let i = Art.image(name) {
            Image(nsImage: i).resizable().interpolation(.high).frame(width: w, height: h)
        }
    }

    private func drape(_ w: CGFloat, _ h: CGFloat) -> some View {
        picture("Drape", w, h)
            .clipShape(DrapeEdge(shut: shut))
            .shadow(color: Color(hex: 0x22133E, alpha: 0.31), radius: 2, x: 3, y: 1)
    }
}

/// 왼쪽 커튼의 안쪽 곡선. 닫힐수록 각 점의 x가 오른쪽 끝(100)으로 펴진다.
struct DrapeEdge: Shape {
    var shut: Double
    var animatableData: Double {
        get { shut }
        set { shut = newValue }
    }

    static let points: [(Double, Double)] = [
        (0, 0), (100, 0), (97, 10), (93, 20), (87, 30), (80, 40), (71, 50),
        (60, 60), (48, 68), (56, 75), (64, 84), (70, 92), (75, 100), (0, 100),
    ]

    func path(in r: CGRect) -> Path {
        var p = Path()
        for (i, (x, y)) in Self.points.enumerated() {
            // 첫 점과 마지막 점은 왼쪽에 고정한다.
            let nx = i == 0 || i == Self.points.count - 1 ? x : x + (100 - x) * shut
            let pt = CGPoint(x: r.minX + r.width * nx / 100, y: r.minY + r.height * y / 100)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        p.closeSubpath()
        return p
    }
}
