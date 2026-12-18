import Foundation

final class FakeScreen: Screen {
    var v: Float?; var fail = false; var writes = 0
    init(_ v: Float?) { self.v = v }
    func read() -> Float? { v }
    func write(_ n: Float) -> Bool { if fail || v == nil { return false }; v = n; writes += 1; return true }
}
final class FakeStore: Store {
    var v: Float?; var fail = false
    func load() -> Float? { v }
    func save(_ n: Float?) -> Bool { if fail { return false }; v = n; return true }
}
var failed = 0
func check(_ name: String, _ ok: Bool) { print(ok ? "PASS" : "FAIL", name); if !ok { failed += 1 } }
func make(_ b: Float?, saved: Float? = nil) -> (FakeScreen, FakeStore, Dimmer) {
    let s = FakeScreen(b), t = FakeStore(); t.v = saved
    return (s, t, Dimmer(screen: s, store: t, log: { _ in }))
}

/// 끊김이 확정될 만큼 확인한다.
func end(_ d: Dimmer, _ now: TimeInterval) { for i in 0..<Dimmer.endCount { d.tick(connected: false, now: now + Double(i)) } }

do { let (s, t, d) = make(0.6)
    d.tick(connected: true, now: 0); check("한 번만 잡히면 내리지 않음", s.v == 0.6)
    d.tick(connected: true, now: 2); check("접속되면 0으로 내림", s.v == 0 && t.v == 0.6)
    d.tick(connected: false, now: 4); check("잠깐 끊기면 그대로", s.v == 0)
    d.tick(connected: false, now: 5); d.tick(connected: false, now: 5.5); check("세 번 안 보여도 그대로", s.v == 0)
    d.tick(connected: false, now: 6); check("끊기면 원래 밝기로", s.v == 0.6 && t.v == nil)
    d.tick(connected: true, now: 8); d.tick(connected: true, now: 10); check("다시 접속하면 또 내림", s.v == 0) }
do { let (s, _, d) = make(0.6)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2)
    s.v = 0.3; d.tick(connected: true, now: 6); check("접속 직후 저절로 밝아지면 다시 내림", s.v == 0)
    s.v = 0.4; d.tick(connected: true, now: 30); check("나중에 직접 올리면 그대로 둠", s.v == 0.4)
    end(d, 32); check("원래보다 어두우면 끊길 때 원래 밝기로", s.v == 0.6) }
do { let (s, t, d) = make(0.6)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); s.v = 0.9; d.tick(connected: true, now: 30)
    end(d, 32); check("더 밝게 올렸으면 끊겨도 유지", s.v == 0.9 && t.v == nil) }
do { let (s, t, d) = make(0.6)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); s.v = 0.05; d.tick(connected: true, now: 60)
    check("자동 밝기가 슬쩍 올리면 언제든 다시 내림", s.v == 0)
    s.v = 0.05; end(d, 62); check("슬쩍 올라간 채 끊겨도 원래 밝기로", s.v == 0.6 && t.v == nil) }
do { let (s, _, d) = make(0.6); s.fail = true
    for i in 0..<20 { d.tick(connected: true, now: Double(i * 2)) }; check("내리지 못하면 실패로 알림", !d.dimmed && s.v == 0.6)
    s.fail = false; d.tick(connected: true, now: 42); check("늦게라도 성공할 때까지 시도", d.dimmed && s.v == 0) }
do { let (s, t, d) = make(0, saved: 0.7)
    end(d, 0); check("중간에 꺼졌다 켜져도 복구", s.v == 0.7 && t.v == nil) }
do { let (s, t, d) = make(0, saved: 0.7)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); check("접속 중 재시작해도 원래 밝기를 0으로 덮지 않음", t.v == 0.7)
    d.restore(); check("종료할 때 복구", s.v == 0.7) }
do { let (s, t, d) = make(0.6)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); s.v = nil
    end(d, 4); check("화면이 없으면 기억 유지", t.v == 0.6)
    s.v = 0; d.tick(connected: false, now: 8); check("화면이 돌아오면 복구", s.v == 0.6) }
do { let (s, _, d) = make(nil)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); s.v = 0.5
    d.tick(connected: true, now: 60); check("덮개를 나중에 열어도 내림", s.v == 0) }
do { let (s, t, d) = make(0.6); t.fail = true
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); check("저장 실패하면 내리지 않음", s.v == 0.6) }
do { let (s, t, d) = make(0.6)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); s.fail = true
    end(d, 4); check("복구 실패하면 기억 유지", t.v == 0.6)
    s.fail = false; d.tick(connected: false, now: 8); check("복구 재시도", s.v == 0.6) }
do { let (s, _, d) = make(0.6)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2)
    for i in 0..<5 { d.tick(connected: nil, now: Double(4 + i)) }; check("확인 실패는 끊김으로 보지 않음", s.v == 0) }

do { let (s, t, d) = make(0.6)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); d.stop()
    check("기능을 끄면 접속 중이어도 복구", s.v == 0.6 && t.v == nil && !d.inSession) }
do { let (s, t, d) = make(0.6)
    check("미리 보기는 내렸다가 복구", d.preview() && s.v == 0 && t.v == 0.6); s.v = 0.1; d.restore(); check("미리 보기 중 밝아져도 원래 밝기로", s.v == 0.6 && t.v == nil)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); check("접속 중에는 미리 보기 안 함", !d.preview() && t.v == 0.6) }

do { let (s, _, d) = make(0.6)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); s.v = nil
    for i in 2..<6 { d.tick(connected: false, now: Double(i * 2)) }
    for i in 6..<10 { d.tick(connected: true, now: Double(i * 2)) }
    s.v = 0.6; d.tick(connected: true, now: 40); check("덮개 닫고 재접속한 뒤 열어도 내림", s.v == 0)
    end(d, 42); check("그 뒤 끊기면 복구", s.v == 0.6) }
do { let (s, _, d) = make(0.6)
    d.tick(connected: true, now: 0); d.tick(connected: true, now: 2); s.v = 0.4; d.tick(connected: true, now: 30)
    d.tick(connected: false, now: 32); d.tick(connected: true, now: 34); d.tick(connected: true, now: 36)
    check("확인을 한 번 놓쳐도 직접 올린 밝기 유지", s.v == 0.4) }
do { var bad = 0
    for _ in 0..<20000 {
        let (s, t, d) = make(0.6); var now = 0.0
        for _ in 0..<40 {
            now += 2
            switch Int.random(in: 0..<10) {
            case 0: s.v = s.v == nil ? Float.random(in: 0...0.6) : nil
            case 1: s.fail.toggle()
            case 2: if s.v != nil, d.inSession { s.v = Float.random(in: 0...0.5) }
            case 3: d.stop()
            case 4: if d.preview() { d.restore() }
            default: d.tick(connected: [true, true, false, nil].randomElement()!, now: now)
            }
            if d.saved != nil, d.saved != t.v { bad += 1 }
        }
        let remembered = d.saved
        s.fail = false; if s.v == nil { s.v = 0 }
        end(d, now + 2)
        if d.saved != nil || t.v != nil || (remembered != nil && s.v! < remembered!) { bad += 1 }
    }
    check("무작위 2만 번: 끝나면 기억한 밝기로 복구", bad == 0) }

check("접속 표시 감지", hasIncomingScreenSharing(assertions: [("powerd", "PreventUserIdleSystemSleep"), ("screensharingd", "PreventSystemSleep")]))
check("끊긴 뒤 남는 표시는 제외", !hasIncomingScreenSharing(assertions: [("screensharingd", "UserIsActive")]))
check("다른 프로그램의 표시는 제외", !hasIncomingScreenSharing(assertions: [("backupd", "PreventSystemSleep")]))
check("표시가 없으면 접속 없음", !hasIncomingScreenSharing(assertions: []))
print(failed == 0 ? "전부 통과" : "\(failed)개 실패"); exit(failed == 0 ? 0 : 1)
