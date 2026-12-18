import Foundation
import os
import ServiceManagement

struct Visit: Codable, Equatable {
    var start: Date
    var end: Date
}

@MainActor
final class AppModel: ObservableObject {
    enum Phase: Equatable {
        case off            // 자동 끄기를 꺼 둠
        case watching       // 접속을 기다리는 중
        case closed         // 접속 중, 화면을 어둡게 함
        case raised         // 접속 중, 누가 밝기를 직접 올림
        case failed         // 접속 중인데 아직 어둡게 하지 못함
        case preview        // 미리 보기 중
        case noScreen       // 내장 화면이 없음 (덮개를 닫은 상태 등)
        case unsupported    // 밝기를 조절할 수 없는 macOS
    }

    @Published private(set) var phase: Phase = .watching
    @Published private(set) var brightness: Float?
    @Published private(set) var original: Float?
    @Published private(set) var since: Date?
    @Published private(set) var visits: [Visit] = []
    @Published private(set) var opensAtLogin = false
    @Published private(set) var loginProblem: String?
    @Published private(set) var enabled = true
    /// 미리 보기가 끝나는 시각. 화면에 남은 초를 보여 줄 때만 쓴다.
    @Published private(set) var previewUntil: Date?

    private let defaults = UserDefaults.standard
    private let screen: Screen?
    private let dimmer: Dimmer?
    /// 화면 시안용 모델인지
    private let isSample: Bool
    private var timer: DispatchSourceTimer?
    private var previewEnd: DispatchWorkItem?
    private var previewing: Bool { previewEnd != nil }
    private var activity: NSObjectProtocol?
    private static let logger = Logger(subsystem: "local.curtaincall", category: "dimmer")

    init(screen: Screen?, store: Store) {
        self.screen = screen
        isSample = false
        dimmer = screen.map { Dimmer(screen: $0, store: store, log: { Self.logger.notice("\($0, privacy: .public)") }) }
    }

    /// 화면 시안을 찍을 때 쓰는, 아무것도 조절하지 않는 모델
    init(sample phase: Phase, brightness: Float?, original: Float? = nil, since: Date? = nil, visits: [Visit] = [], opensAtLogin: Bool = true, loginProblem: String? = nil) {
        screen = nil
        dimmer = nil
        isSample = true
        self.phase = phase
        self.brightness = brightness
        self.original = original
        self.since = since
        self.visits = visits
        enabled = phase != .off
        self.opensAtLogin = opensAtLogin
        self.loginProblem = loginProblem
        if phase == .preview { previewUntil = Date() + 3 }
    }

    /// 시안 모델에서만 상태를 바꾼다 (움직임 확인용). 실제 모델에서는 아무것도 안 한다.
    func showSample(_ p: Phase, brightness b: Float?) {
        guard isSample else { return }
        phase = p
        brightness = b
    }

    func start() {
        enabled = defaults.object(forKey: "enabled") as? Bool ?? true
        if let d = defaults.data(forKey: "visits"), let v = try? JSONDecoder().decode([Visit].self, from: d) { visits = v }
        refreshLoginItem()
        refresh()
        guard dimmer != nil else { return }
        // 창이 없어도 macOS가 확인 주기를 늦추지 않게 한다.
        activity = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "화면 공유 접속 확인")
        let t = DispatchSource.makeTimerSource(queue: .global(qos: .utility))
        t.schedule(deadline: .now(), repeating: 1, leeway: .milliseconds(100))
        t.setEventHandler { [weak self] in
            let c = checkConnection()
            DispatchQueue.main.async { self?.tick(c) }
        }
        t.resume()
        timer = t
    }

    /// 앱을 끌 때 화면이 어두운 채로 남지 않게 한다.
    func shutDown() {
        timer?.cancel()
        endPreview()
        dimmer?.stop()
        closeVisit()
    }

    func setEnabled(_ on: Bool) {
        enabled = on
        defaults.set(on, forKey: "enabled")
        if !on {
            endPreview()
            dimmer?.stop()
            closeVisit()
        }
        refresh()
    }

    func preview() {
        guard phase == .watching || phase == .off, !previewing, let dimmer, dimmer.preview() else { return }
        let end = DispatchWorkItem { [weak self] in
            self?.endPreview()
            self?.refresh()
        }
        previewEnd = end
        previewUntil = Date() + 3
        refresh()
        DispatchQueue.main.asyncAfter(deadline: .now() + 3, execute: end)
    }

    private func endPreview() {
        guard let end = previewEnd else { return }
        end.cancel()
        previewEnd = nil
        previewUntil = nil
        dimmer?.restore()
    }

    func setOpensAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            loginProblem = nil
        } catch {
            loginProblem = "설정하지 못했어요. 시스템 설정의 로그인 항목에서 바꿔 주세요."
        }
        refreshLoginItem()
    }

    func refreshLoginItem() {
        let s = SMAppService.mainApp.status
        opensAtLogin = s == .enabled
        if s == .requiresApproval { loginProblem = "시스템 설정의 로그인 항목에서 커튼콜을 허용해 주세요." }
        else if s == .enabled { loginProblem = nil }
    }

    private func tick(_ connected: Bool?) {
        guard !previewing, let dimmer else { return }
        dimmer.tick(connected: enabled ? connected : connected.map { _ in false }, now: ProcessInfo.processInfo.systemUptime)
        if dimmer.inSession, since == nil { since = Date() }
        // 한 번 놓친 확인으로 기록이 쪼개지지 않게, 끊김이 확정된 뒤에만 닫는다.
        if dimmer.sessionEnded { closeVisit() }
        refresh()
    }

    private func closeVisit() {
        guard let start = since else { return }
        since = nil
        visits = Array(([Visit(start: start, end: Date())] + visits).prefix(20))
        if let d = try? JSONEncoder().encode(visits) { defaults.set(d, forKey: "visits") }
    }

    private func refresh() {
        let b = screen?.read()
        let next: Phase
        if screen == nil { next = .unsupported }
        else if previewing { next = .preview }
        else if !enabled { next = .off }
        else if b == nil { next = .noScreen }
        else if since != nil { next = dimmer?.dimmed != true ? .failed : (b ?? 0) <= Dimmer.drift ? .closed : .raised }
        else { next = .watching }
        // 값이 그대로면 화면을 다시 그리지 않는다.
        if phase != next { phase = next }
        if brightness != b { brightness = b }
        if original != dimmer?.saved { original = dimmer?.saved }
    }
}
