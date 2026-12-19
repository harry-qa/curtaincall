import Foundation

/// 화면 밝기를 읽고 쓰는 대상. 시험할 때는 가짜로 바꿔 끼운다.
protocol Screen: AnyObject {
    func read() -> Float?            // 내장 화면이 없거나 읽지 못하면 nil
    func write(_ v: Float) -> Bool
}

/// 원래 밝기를 기억하는 곳. 프로그램이 꺼져도 남아 있어야 한다.
protocol Store: AnyObject {
    func load() -> Float?
    func save(_ v: Float?) -> Bool   // nil이면 지운다
}

/// 접속 여부를 받아 밝기를 내리고 되돌리는 판단만 담당한다.
final class Dimmer {
    static let confirmCount = 2            // 연속 몇 번 확인돼야 접속으로 볼지
    static let endCount = 4                // 연속 몇 번 안 보여야 끊김으로 볼지
    static let holdSeconds: TimeInterval = 10  // 접속 직후 자동 밝기가 다시 올리면 또 내리는 시간
    /// 자동 밝기가 슬쩍 올린 정도. 밝기 키 한 칸(약 6%)보다 작아서 사람이 올린 것과 구분된다.
    static let drift: Float = 0.05

    private let screen: Screen
    private let store: Store
    private let log: (String) -> Void
    /// 되돌려 놓을 원래 밝기. 내린 적이 없으면 nil
    private(set) var saved: Float?
    private var hits = 0
    private var misses = 0
    private var checkFailing = false
    private var dimmedAt: TimeInterval?
    /// 이번 접속에서 밝기를 실제로 내렸는지
    private(set) var dimmed = false

    init(screen: Screen, store: Store, log: @escaping (String) -> Void) {
        self.screen = screen
        self.store = store
        self.log = log
        saved = store.load()
    }

    /// 확인을 거쳐 지금 접속 중이라고 판단한 상태. 끊김이 확정될 때까지 유지된다.
    private(set) var inSession = false

    /// 끊김이 확정된 상태
    var sessionEnded: Bool { misses >= Self.endCount }

    /// 자동 끄기를 껐을 때: 접속 중이어도 바로 되돌린다.
    func stop() {
        hits = 0
        inSession = false
        dimmedAt = nil
        restore()
    }

    /// 미리 보기: 접속 없이 잠깐 내린다. 부른 쪽이 restore()로 되돌린다.
    func preview() -> Bool {
        guard saved == nil, !inSession, let current = screen.read(), store.save(current) else { return false }
        saved = current
        if screen.write(0) { return true }
        saved = nil
        _ = store.save(nil)
        return false
    }

    /// connected가 nil이면 확인에 실패한 것이므로 아무것도 바꾸지 않는다.
    func tick(connected: Bool?, now: TimeInterval) {
        guard let connected else {
            if !checkFailing { log("접속 확인 실패, 지금 상태를 유지함") }
            checkFailing = true
            return
        }
        checkFailing = false
        if connected {
            misses = 0
            hits = min(hits + 1, Self.confirmCount)
            if !inSession, hits >= Self.confirmCount {
                inSession = true
                dimmed = false
            }
            if inSession { dim(now: now) }
        } else {
            hits = 0
            misses = min(misses + 1, Self.endCount)
            if misses >= Self.endCount {
                inSession = false
                dimmedAt = nil
                restore()
            }
        }
    }

    private func dim(now: TimeInterval) {
        guard let current = screen.read() else { return }
        if saved == nil {
            guard store.save(current) else {
                log("원래 밝기를 저장하지 못해 밝기를 내리지 않음")
                return
            }
            saved = current
        }
        if !dimmed {
            // 처음 한 번은 성공할 때까지 계속 시도한다.
            guard screen.write(0) else { log("밝기 내리기 실패, 다시 시도 예정"); return }
            dimmed = true
            dimmedAt = now
            log("접속 감지: 밝기 \(percent(current)) → 0%")
        } else if current > 0, current <= Self.drift || now - (dimmedAt ?? now) <= Self.holdSeconds {
            _ = screen.write(0)
        }
    }

    /// 원래 밝기로 되돌린다. 화면이 없으면 다음 확인 때 다시 시도한다.
    /// 그새 누가 원래보다 더 밝게 올렸으면 그대로 둔다.
    @discardableResult
    func restore() -> Bool {
        guard let original = saved else { return true }
        guard let current = screen.read() else { return false }
        if current < original {
            guard screen.write(original) else { log("밝기 복구 실패, 다시 시도 예정"); return false }
            log("밝기 \(percent(original))로 복구")
        }
        saved = nil
        dimmed = false
        if !store.save(nil) { log("저장 파일 지우기 실패") }
        return true
    }

    private func percent(_ v: Float) -> String { "\(Int((v * 100).rounded()))%" }
}

/// 창과 메뉴 막대 아이콘이 보여 줄 상태
enum CurtainCallPhase: Equatable {
    case off            // 자동 끄기를 꺼 둠
    case watching       // 접속을 기다리는 중
    case closed         // 접속 중, 화면을 어둡게 함
    case raised         // 접속 중, 누가 밝기를 직접 올림
    case failed         // 접속 중인데 아직 어둡게 하지 못함
    case screenOff      // 접속 중, macOS가 내장 화면을 꺼 둠 (화면 공유 고성능 모드)
    case preview        // 미리 보기 중
    case noScreen       // 내장 화면이 없음 (덮개를 닫은 상태 등)
    case unsupported    // 밝기를 조절할 수 없는 macOS
}

/// 지금 보여 줄 상태를 정한다.
/// - brightness: 내장 화면 밝기. 화면이 없으면 nil
/// - lidOpen: 덮개가 있고 열려 있는지. 덮개가 열렸는데 접속 중에 내장 화면이 없으면 macOS가 꺼 둔 것이다.
/// - connected: 접속 중으로 기록하고 있는지
/// - dimmed: 이번 접속에서 밝기를 실제로 내렸는지
func decidePhase(supported: Bool, previewing: Bool, enabled: Bool, brightness: Float?, lidOpen: Bool, connected: Bool, dimmed: Bool) -> CurtainCallPhase {
    if !supported { return .unsupported }
    if previewing { return .preview }
    if !enabled { return .off }
    guard let brightness else { return connected && lidOpen ? .screenOff : .noScreen }
    if !connected { return .watching }
    if !dimmed { return .failed }
    return brightness <= Dimmer.drift ? .closed : .raised
}

/// macOS의 "잠자기 막음" 목록에서 화면 공유 접속이 있는지 본다.
/// screensharingd는 접속 중에만 이 표시를 걸고 끊긴 것을 아는 순간 지운다.
/// (프로그램 자체는 끊긴 뒤에도 15초 더 떠 있고, UserIsActive 표시도 그때까지 남아서 기준으로 쓸 수 없다.)
func hasIncomingScreenSharing(assertions: [(process: String, type: String)]) -> Bool {
    assertions.contains { $0.process == "screensharingd" && $0.type == "PreventSystemSleep" }
}
