import AppKit
import SwiftUI

/// 메뉴 막대 창과 첫 실행 창에 함께 쓰는 화면 (폭 354pt). 디자인 가이드 2·4쪽을 따른다.
struct PanelView: View {
    @ObservedObject var model: AppModel
    var quit: () -> Void = {}
    var close: () -> Void = {}
    @State private var showsHistory: Bool
    @State private var showsMenu: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.colorScheme) private var scheme

    /// Esc를 누르면 창 쪽에서 보내는 알림
    static let escape = Notification.Name("CurtainCallEscape")
    /// 창이 닫혔을 때 보내는 알림. 열어 둔 ⋯ 메뉴를 접는다.
    static let hidden = Notification.Name("CurtainCallHidden")

    init(model: AppModel, quit: @escaping () -> Void = {}, close: @escaping () -> Void = {}, showsHistory: Bool = false, showsMenu: Bool = false) {
        self.model = model
        self.quit = quit
        self.close = close
        _showsHistory = State(initialValue: showsHistory)
        _showsMenu = State(initialValue: showsMenu)
    }

    private var phase: AppModel.Phase { model.phase }
    private var shut: Bool { phase == .closed || phase == .screenOff || phase == .preview }
    private var muted: Bool { phase == .off || phase == .noScreen || phase == .unsupported }
    private var canPreview: Bool { phase == .watching || phase == .off }
    // 대비 증가 설정에서는 시스템 글자 색을 쓴다.
    private var ink: Color { contrast == .increased ? Color(nsColor: .labelColor) : Palette.ink }
    private var dim: Color { contrast == .increased ? Color(nsColor: .secondaryLabelColor) : Palette.dim }

    var body: some View {
        VStack(spacing: 0) {
            header
            ZStack {
                stage
                // 밝기 표시 뒤만 흐리게 보이도록, 흐린 무대를 표시 모양으로 오려 겹친다.
                stage.blur(radius: 6).mask(alignment: .bottomTrailing) { bubbleShape.padding(10) }
            }
            .frame(width: 322, height: 129)
            .overlay(alignment: .bottomTrailing) { bubble.padding(10) }
            status
            settings
            previewButton
            notice
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 15)
        .frame(width: 354)
        .foregroundStyle(ink)
        .background(background)
        .overlay {
            if showsMenu {
                Color.black.opacity(0.001).onTapGesture { showsMenu = false }
            }
        }
        .overlay(alignment: .topTrailing) {
            if showsMenu { menu.padding(.top, 45).padding(.trailing, 12) }
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Palette.ring, lineWidth: 0.7))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).inset(by: 0.7).strokeBorder(Palette.edge, lineWidth: 1))
        .onReceive(NotificationCenter.default.publisher(for: Self.escape)) { _ in
            if showsMenu { showsMenu = false } else { close() }
        }
        .onReceive(NotificationCenter.default.publisher(for: Self.hidden)) { _ in showsMenu = false }
        // 상태가 바뀌면 화면 읽기 사용자에게 알린다 (시안의 aria-live).
        .onChange(of: model.phase) {
            NSAccessibility.post(element: NSApp as Any, notification: .announcementRequested,
                                 userInfo: [.announcement: "\(title). \(detail)", .priority: NSAccessibilityPriorityLevel.high.rawValue])
        }
    }

    // MARK: 헤더

    private var header: some View {
        HStack(spacing: 6) {
            if let icon = Art.image("CurtainCall") {
                Image(nsImage: icon).resizable().interpolation(.high).frame(width: 34, height: 34).padding(.leading, -3)
                    .accessibilityHidden(true)
            }
            Text("커튼콜").font(.system(size: 15, weight: .bold))
            Spacer()
            HoverButton(action: { showsMenu.toggle() }) { hover in
                Glyph(name: "More", size: 18)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(hover || showsMenu ? Palette.line : Palette.chip))
            }
            .help("더 보기")
            .accessibilityLabel("더 보기")
            .accessibilityValue(showsMenu ? "펼침" : "접힘")
        }
        .padding(.trailing, 2)
        .frame(height: 53)
    }

    private var menu: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("커튼콜\u{3000}v\(Self.version ?? "")")
                .font(.system(size: 12)).foregroundStyle(dim)
                .padding(.vertical, 6).padding(.horizontal, 9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
                .padding(.bottom, 4)
            HoverButton(action: { showsMenu = false; quit() }) { hover in
                Text("커튼콜 종료").font(.system(size: 13))
                    .foregroundStyle(hover ? Color.white : ink)
                    .padding(.vertical, 6).padding(.horizontal, 9)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(hover ? Palette.control : .clear))
            }
            .help("어두운 상태였다면 원래 밝기로 되돌리고 꺼요")
        }
        .padding(5)
        .frame(width: 166)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Palette.menu))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
        .shadow(color: Color(hex: 0x171624, alpha: 0.19), radius: 12, y: 5)
    }

    // MARK: 무대 위 밝기

    /// macOS가 내장 화면을 꺼 둔 동안에는 밝기를 읽을 수 없어서 "꺼짐"으로 적는다.
    private var brightnessText: String {
        if phase == .screenOff { return "꺼짐" }
        return model.brightness.map { "\(Int(($0 * 100).rounded()))%" } ?? "—"
    }

    private var stage: some View {
        Stage(shut: shut ? 1 : 0, muted: muted, night: shut, reduceMotion: reduceMotion)
            .animation(reduceMotion ? nil : .timingCurve(0.2, 0.78, 0.2, 1, duration: 0.92), value: shut)
    }

    private var bubbleLabel: some View {
        HStack(spacing: 5) {
            Glyph(name: "Sun", size: 14)
            Text(brightnessText).font(.system(size: 12, weight: .semibold)).monospacedDigit()
        }
        .padding(.horizontal, 9)
        .frame(height: 24)
    }

    private var bubbleShape: some View { bubbleLabel.hidden().background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(.black)) }

    private var bubble: some View {
        bubbleLabel
        .foregroundStyle(.white)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Palette.bubble))
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).inset(by: 0.5).stroke(Color.white.opacity(0.19), lineWidth: 1))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(phase == .screenOff ? "내장 화면 꺼짐" : model.brightness == nil ? "밝기 확인 불가" : "화면 밝기 \(brightnessText)")
    }

    // MARK: 상태

    private var dot: Color {
        switch phase {
        case .watching: Palette.ready
        case .closed, .raised, .screenOff, .preview: Palette.tint
        case .failed, .unsupported: Palette.warning
        case .off, .noScreen: Palette.gray
        }
    }

    private var title: String {
        switch phase {
        case .watching: "접속 대기 중"
        case .closed, .raised, .screenOff: "원격 접속 중"
        case .failed: "밝기 조절 재시도 중"
        case .off: "자동 조절 꺼짐"
        case .preview: "미리보기 중"
        case .noScreen: "내장 화면을 찾을 수 없어요"
        case .unsupported: "밝기 조절 불가"
        }
    }

    private var detail: String {
        switch phase {
        case .watching: "원격으로 들어오면 커튼이 닫히고 밝기를 0%로 낮춥니다."
        case .closed: "접속이 끝나면 화면 밝기가 \(model.original.map { "\(Int(($0 * 100).rounded()))%로" } ?? "원래 밝기로") 돌아와요."
        case .raised: "직접 조절한 밝기를 유지하고 있어요."
        case .failed: "화면을 어둡게 하지 못했어요. 다시 시도하고 있어요."
        case .screenOff: "macOS가 내장 화면을 꺼 뒀어요.\n접속이 끝나면 화면 밝기가 \(model.original.map { "\(Int(($0 * 100).rounded()))%로" } ?? "원래 밝기로") 돌아와요."
        case .off: "원격으로 접속해도 화면 밝기를 유지해요."
        case .preview: "잠시 후 원래 밝기로 돌아와요."
        case .noScreen: "MacBook 덮개를 열면 밝기를 다시 확인해요."
        case .unsupported: "이 Mac에서는 내장 화면 밝기를 조절할 수 없어요."
        }
    }

    private var status: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 9) {
                Circle().fill(dot).frame(width: 8, height: 8)
                    .background(Circle().fill(dot.opacity(0.13)).frame(width: 16, height: 16))
                    .padding(.leading, 3).padding(.trailing, 1)
                Text(title).font(.system(size: 20, weight: .bold)).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                // 매초 바뀌는 숫자를 화면 읽기가 계속 읽지 않게 숨긴다.
                timer.accessibilityHidden(true)
            }
            .frame(minHeight: 28)
            Text(detail).font(.system(size: 13)).foregroundStyle(dim)
                .lineSpacing(4).padding(.vertical, 2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 3)
        .padding(.top, 15)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// 접속 중에는 경과 시간, 미리 보기 중에는 남은 초
    @ViewBuilder private var timer: some View {
        if phase == .preview, let until = model.previewUntil {
            TimelineView(.periodic(from: .now, by: 0.25)) { ctx in
                Text("\(max(1, Int(until.timeIntervalSince(ctx.date).rounded(.up))))초").modifier(TimerFont())
            }
        } else if [.closed, .raised, .failed, .screenOff].contains(phase), let since = model.since {
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                Text(Self.elapsed(ctx.date.timeIntervalSince(since))).modifier(TimerFont())
            }
        }
    }

    static func elapsed(_ t: TimeInterval) -> String {
        let s = max(0, Int(t))
        return String(format: "%02d:%02d:%02d", s / 3600, s / 60 % 60, s % 60)
    }

    // MARK: 설정과 기록

    private var settings: some View {
        VStack(spacing: 0) {
            SwitchRow(icon: "DisplayMoon", title: "접속 시 화면 어둡게", dim: dim,
                      isOn: .init(get: { model.enabled && phase != .unsupported }, set: { model.setEnabled($0) }),
                      disabled: phase == .unsupported || phase == .preview, separator: false)
            SwitchRow(icon: "Power", title: "로그인 시 자동 실행", dim: dim,
                      isOn: .init(get: { model.opensAtLogin }, set: { model.setOpensAtLogin($0) }))
            if let p = model.loginProblem ?? model.loginHint {
                Text(p).font(.system(size: 12)).foregroundStyle(dim)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 43).padding(.trailing, 14).padding(.bottom, 11)
            }
            historyRow
            if showsHistory { historyLog }
        }
        .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(Palette.card))
        .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 15, style: .continuous).strokeBorder(Palette.line, lineWidth: 1))
    }

    private var historySummary: String {
        guard let last = model.visits.first else { return "기록 없음" }
        return showsHistory ? "최근 \(min(3, model.visits.count))회" : Self.day(last.start)
    }

    private var historyRow: some View {
        HoverButton(action: { showsHistory.toggle() }) { hover in
            HStack(spacing: 8) {
                Glyph(name: "History", size: 18).foregroundStyle(dim).padding(.trailing, 3)
                Text("최근 접속").font(.system(size: 14, weight: .medium))
                Spacer(minLength: 8)
                Text(historySummary).font(.system(size: 12)).foregroundStyle(dim).monospacedDigit()
                Glyph(name: "Chevron", size: 14).foregroundStyle(dim)
                    .rotationEffect(.degrees(showsHistory ? 90 : 0))
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: showsHistory)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 46)
            .contentShape(Rectangle())
            .background(hover ? Palette.hover : .clear)
        }
        .overlay(alignment: .top) { Separator() }
        .accessibilityLabel("최근 접속")
        .accessibilityValue("\(historySummary), \(showsHistory ? "펼침" : "접힘")")
    }

    private var historyLog: some View {
        VStack(alignment: .leading, spacing: 0) {
            if model.visits.isEmpty {
                Text("원격 접속이 끝나면 여기에 기록돼요.").frame(minHeight: 17).padding(.vertical, 4)
            }
            ForEach(Array(model.visits.prefix(3).enumerated()), id: \.offset) { _, v in
                HStack {
                    Text(Self.day(v.start))
                    Spacer()
                    Text(Self.length(v))
                }
                .frame(minHeight: 17)
                .padding(.vertical, 4)
            }
        }
        .font(.system(size: 12)).monospacedDigit().foregroundStyle(dim)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.leading, 43).padding(.trailing, 16).padding(.bottom, 11)
    }

    // MARK: 미리 보기와 안내

    private var previewButton: some View {
        HoverButton(action: { model.preview() }) { hover in
            HStack(spacing: 7) {
                if phase == .preview {
                    Glyph(name: "Moon", size: 18)
                    Text("미리보기 중")
                } else {
                    Glyph(name: "Play", size: 16)
                    Text("3초 미리보기")
                }
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(canPreview ? Palette.tint : Palette.disabled)
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(canPreview ? Palette.button : Palette.chip))
            .brightness(canPreview && hover ? (scheme == .dark ? 0.06 : -0.03) : 0)
            .contentShape(Rectangle())
        }
        .disabled(!canPreview)
        .padding(.top, 12)
        .help("실제로 화면을 3초 동안 어둡게 했다가 되돌려요")
    }

    private var notice: some View {
        HStack(spacing: 5) {
            Glyph(name: "Lock", size: 13)
            Text("화면만 어두워져요. Mac은 잠기지 않습니다.")
        }
        .font(.system(size: 12))
        .foregroundStyle(dim)
        .frame(maxWidth: .infinity, minHeight: 17)
        .padding(.top, 11)
    }

    @ViewBuilder private var background: some View {
        if reduceTransparency {
            Palette.baseSolid
        } else {
            ZStack { Blur(); Palette.base }
        }
    }

    // MARK: 글자 만들기

    static let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String

    private static func formatter(_ f: String) -> DateFormatter {
        let d = DateFormatter(); d.locale = Locale(identifier: "ko_KR"); d.dateFormat = f; return d
    }
    private static let time = formatter("HH:mm")
    private static let date = formatter("M월 d일 HH:mm")
    private static let fullDate = formatter("yyyy년 M월 d일 HH:mm")
    static func clock(_ d: Date) -> String { time.string(from: d) }
    static func day(_ d: Date) -> String {
        if Calendar.current.isDateInToday(d) { return "오늘 " + clock(d) }
        if Calendar.current.isDateInYesterday(d) { return "어제 " + clock(d) }
        // 올해가 아니면 연도를 붙인다.
        let cal = Calendar.current
        return cal.component(.year, from: d) == cal.component(.year, from: Date()) ? date.string(from: d) : fullDate.string(from: d)
    }
    static func length(_ v: Visit) -> String {
        let m = Int(v.end.timeIntervalSince(v.start) / 60)
        return m < 1 ? "1분 미만" : m < 60 ? "\(m)분" : m % 60 == 0 ? "\(m / 60)시간" : "\(m / 60)시간 \(m % 60)분"
    }
}

private struct TimerFont: ViewModifier {
    func body(content: Content) -> some View {
        content.font(.system(size: 13, weight: .semibold)).monospacedDigit().foregroundStyle(Palette.tint)
    }
}

/// 설정 묶음 안의 구분선. 아이콘 다음, 글자 시작점에서 그린다.
private struct Separator: View {
    var body: some View {
        Rectangle().fill(Palette.line).frame(height: 1).padding(.leading, 43).padding(.trailing, 14)
    }
}

/// 행 전체를 눌러 켜고 끌 수 있는 스위치 줄 (46pt)
private struct SwitchRow: View {
    let icon: String
    let title: String
    let dim: Color
    @Binding var isOn: Bool
    var disabled = false
    var separator = true
    @State private var hover = false

    var body: some View {
        HStack(spacing: 11) {
            HStack(spacing: 11) {
                Glyph(name: icon, size: 18).foregroundStyle(dim)
                Text(title).font(.system(size: 14, weight: .medium))
                Spacer(minLength: 8)
            }
            .contentShape(Rectangle())
            .onTapGesture { if !disabled { isOn.toggle() } }
            // 크기는 OS가 정하되, 시안(34 × 21pt)에 가장 가까운 작은 크기를 쓴다.
            Toggle(title, isOn: $isOn).labelsHidden().toggleStyle(.switch).controlSize(.small).tint(Palette.control)
        }
        // 화면 읽기에서는 줄 전체를 스위치 하나로 읽는다.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(isOn ? "켬" : "끔")
        .accessibilityAddTraits(.isToggle)
        .accessibilityAction { if !disabled { isOn.toggle() } }
        .padding(.horizontal, 14)
        .frame(minHeight: 46)
        .background(hover && !disabled ? Palette.hover : .clear)
        .onHover { hover = $0 }
        .overlay(alignment: .top) { if separator { Separator() } }
        .disabled(disabled)
        .opacity(disabled ? 0.6 : 1)
    }
}

/// 마우스를 올렸는지 알려 주는 단추
private struct HoverButton<Label: View>: View {
    let action: () -> Void
    @ViewBuilder let label: (Bool) -> Label
    @State private var hover = false
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) { label(hover && isEnabled) }
            .buttonStyle(Pressable())
            .onHover { hover = $0 }
    }
}

private struct Pressable: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.99 : 1)
    }
}

/// 창 뒤를 흐리게 보이게 하는 배경
private struct Blur: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let v = NSVisualEffectView()
        v.material = .popover
        v.blendingMode = .behindWindow
        v.state = .active
        return v
    }
    func updateNSView(_ v: NSVisualEffectView, context: Context) {}
}
