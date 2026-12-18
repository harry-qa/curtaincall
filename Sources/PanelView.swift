import SwiftUI

struct PanelView: View {
    @ObservedObject var model: AppModel
    var quit: () -> Void = {}
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isClosed: Bool { model.phase == .closed || model.phase == .preview }
    private var light: Double {
        switch model.phase {
        case .off, .noScreen, .unsupported: 0.12
        case .closed, .preview: 0
        // 낮은 밝기도 그림에서 켜져 보이게 아래쪽을 조금 올린다.
        case .watching, .raised, .failed: 0.35 + 0.65 * Double(model.brightness ?? 0)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Stage(closed: isClosed ? 1 : 0, light: light)
                .frame(height: 206)
                .animation(reduceMotion ? nil : .timingCurve(0.22, 1, 0.36, 1, duration: 1.1), value: isClosed)
                .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: light)
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.system(size: 20, weight: .bold))
                    Text(detail).font(.system(size: 13)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
                VStack(alignment: .leading, spacing: 12) {
                    toggle("접속하면 화면 끄기", isOn: .init(get: { model.enabled }, set: { model.setEnabled($0) }))
                        .disabled(model.phase == .unsupported)
                    toggle("맥을 켜면 자동으로 실행", isOn: .init(get: { model.opensAtLogin }, set: { model.setOpensAtLogin($0) }))
                    if let p = model.loginProblem {
                        Text(p).font(.system(size: 12)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Divider()
                visits
                Divider()
                HStack {
                    Button("3초 미리 보기") { model.preview() }
                        .disabled(!(model.phase == .watching || model.phase == .off))
                        .help("실제로 화면을 3초 동안 어둡게 했다가 되돌려요")
                    Spacer()
                    Button("커튼콜 종료", action: quit).help("어두운 상태였다면 원래 밝기로 되돌리고 꺼요")
                }
                .controlSize(.large)
                HStack(alignment: .firstTextBaseline) {
                    Text("화면만 어둡게 해요. 맥을 잠그지는 않습니다.")
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 8)
                    if let v = Self.version { Text("v\(v)").monospacedDigit().foregroundStyle(.tertiary) }
                }
                .font(.system(size: 12))
            }
            .padding(20)
        }
        .frame(width: 340)
    }

    private func toggle(_ name: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) { Text(name).font(.system(size: 13)).frame(maxWidth: .infinity, alignment: .leading) }
            .toggleStyle(.switch)
            .tint(.velvet)
    }

    @ViewBuilder private var visits: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("최근 접속").font(.system(size: 13, weight: .semibold))
            if model.visits.isEmpty {
                Text("아직 없어요. 폰이나 맥미니로 접속하면 여기에 남아요.")
                    .font(.system(size: 12)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            ForEach(Array(model.visits.prefix(3).enumerated()), id: \.offset) { _, v in
                HStack {
                    Text(Self.day(v.start))
                    Spacer()
                    Text(Self.length(v)).foregroundStyle(.secondary)
                }
                .font(.system(size: 12)).monospacedDigit()
            }
        }
    }

    private var title: String {
        switch model.phase {
        case .off: "꺼져 있어요"
        case .watching: "접속을 기다리고 있어요"
        case .closed: "화면을 어둡게 했어요"
        case .raised: "접속 중이에요"
        case .failed: "아직 어둡게 하지 못했어요"
        case .preview: "미리 보는 중이에요"
        case .noScreen: "맥북 화면이 닫혀 있어요"
        case .unsupported: "밝기를 조절할 수 없어요"
        }
    }

    private var detail: String {
        switch model.phase {
        case .off: "원격으로 접속해도 화면이 그대로 보여요."
        case .watching: "원격으로 들어오면 커튼이 닫히고 밝기가 0이 됩니다."
        case .closed:
            "\(model.since.map { Self.clock($0) + "부터 접속 중. " } ?? "")끊기면 \(model.original.map { "\(Int(($0 * 100).rounded()))%로" } ?? "원래 밝기로") 돌아와요."
        case .raised: "누가 밝기를 올려서 그대로 뒀어요."
        case .failed: "접속 중이라 계속 시도하고 있어요."
        case .preview: "3초 뒤에 원래 밝기로 돌아와요."
        case .noScreen: "화면을 열면 다시 확인할게요."
        case .unsupported: "이 macOS에서는 밝기 조절 기능을 찾지 못했어요."
        }
    }

    private static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String

    private static func formatter(_ f: String) -> DateFormatter {
        let d = DateFormatter(); d.locale = Locale(identifier: "ko_KR"); d.dateFormat = f; return d
    }
    private static let time = formatter("HH:mm")
    private static let date = formatter("M월 d일 HH:mm")
    static func clock(_ d: Date) -> String { time.string(from: d) }
    static func day(_ d: Date) -> String {
        if Calendar.current.isDateInToday(d) { return "오늘 " + clock(d) }
        if Calendar.current.isDateInYesterday(d) { return "어제 " + clock(d) }
        return date.string(from: d)
    }
    static func length(_ v: Visit) -> String {
        let m = Int(v.end.timeIntervalSince(v.start) / 60)
        return m < 1 ? "1분 미만" : m < 60 ? "\(m)분" : m % 60 == 0 ? "\(m / 60)시간" : "\(m / 60)시간 \(m % 60)분"
    }
}
