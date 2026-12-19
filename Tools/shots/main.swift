// 상태별 화면을 그림으로 저장한다(실제 밝기는 안 건드림): shots <DesignAssets 폴더> <저장 폴더> [이름 필터]
// 버전 표시를 보려면 Info.plist를 넣어 빌드한다 (README의 개발 항목 참고).
import AppKit
import SwiftUI

final class KeyPanel: NSPanel { override var canBecomeKey: Bool { true } }

MainActor.assumeIsolated {
    let app = NSApplication.shared
    app.setActivationPolicy(.accessory)
    Art.folder = URL(fileURLWithPath: CommandLine.arguments[1])
    let out = CommandLine.arguments[2]
    let only = CommandLine.arguments.count > 3 ? CommandLine.arguments[3] : nil
    let now = Date()
    let v = [Visit(start: now - 9000, end: now - 6480), Visit(start: now - 90000, end: now - 85500), Visit(start: now - 100000, end: now - 99520)]
    // 모델은 찍기 직전에 만든다 (미리보기 남은 초가 미리 줄어들지 않게).
    let all: [(String, () -> AppModel, Bool, Bool)] = [
        ("watching", { AppModel(sample: .watching, brightness: 0.68, visits: v) }, false, false),
        ("closed", { AppModel(sample: .closed, brightness: 0, original: 0.68, since: now - 765, visits: v) }, false, false),
        ("closed-unknown", { AppModel(sample: .closed, brightness: 0, since: now - 765, visits: v) }, false, false),
        ("raised", { AppModel(sample: .raised, brightness: 0.4, original: 0.68, since: now - 765, visits: v) }, false, false),
        ("failed", { AppModel(sample: .failed, brightness: 0.68, since: now - 10, visits: v) }, false, false),
        ("screenOff", { AppModel(sample: .screenOff, brightness: nil, original: 0.47, since: now - 765, visits: v) }, false, false),
        ("screenOff-unknown", { AppModel(sample: .screenOff, brightness: nil, since: now - 765, visits: v) }, false, false),
        ("off", { AppModel(sample: .off, brightness: 0.68, visits: v) }, false, false),
        ("preview", { AppModel(sample: .preview, brightness: 0, visits: v) }, false, false),
        ("noScreen", { AppModel(sample: .noScreen, brightness: nil, visits: v) }, false, false),
        ("unsupported", { AppModel(sample: .unsupported, brightness: nil, visits: v) }, false, false),
        ("history", { AppModel(sample: .watching, brightness: 0.68, visits: v, opensAtLogin: false) }, true, false),
        ("empty", { AppModel(sample: .watching, brightness: 0.68) }, true, false),
        ("menu", { AppModel(sample: .watching, brightness: 0.68, visits: v) }, false, true),
        ("first-run", { AppModel(sample: .watching, brightness: 0.68, opensAtLogin: false, loginHint: "켜 두면 Mac에 로그인할 때 커튼콜이 함께 시작돼요.") }, false, false),
        ("login-failed", { AppModel(sample: .watching, brightness: 0.68, visits: v, opensAtLogin: false, loginProblem: "설정하지 못했어요.\n시스템 설정의 로그인 항목에서 바꿔 주세요.") }, false, false),
        ("login-problem", { AppModel(sample: .watching, brightness: 0.68, visits: v, opensAtLogin: false, loginProblem: "시스템 설정의 로그인 항목에서 커튼콜을 허용해 주세요.") }, false, false),
    ]
    // anim: 대기 → 접속으로 바뀔 때 커튼과 달이 움직이는 모습을 시간대별로 찍는다.
    if only == "anim" {
        let model = AppModel(sample: .watching, brightness: 0.68, visits: v)
        let host = NSHostingView(rootView: PanelView(model: model))
        let win = KeyPanel(contentRect: .init(origin: .init(x: 100, y: 100), size: host.fittingSize), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        win.appearance = NSAppearance(named: .darkAqua)
        win.isOpaque = false
        win.backgroundColor = .clear
        win.hasShadow = false
        win.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)) - 1)
        win.contentView = host
        win.makeKeyAndOrderFront(nil)
        RunLoop.main.run(until: Date() + 1)
        func snap(_ label: String) {
            let cap = Process()
            cap.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            cap.arguments = ["-x", "-o", "-l", "\(win.windowNumber)", "\(out)/anim-\(label).png"]
            try! cap.run(); cap.waitUntilExit()
        }
        for (label, p, b) in [("close", AppModel.Phase.closed, Float(0)), ("open", .watching, 0.68)] {
            let t0 = Date()
            model.showSample(p, brightness: b)
            for at in [0.15, 0.3, 0.45, 0.6, 0.8, 1.0, 1.4] {
                RunLoop.main.run(until: t0 + at)
                snap("\(label)-\(String(format: "%.2f", Date().timeIntervalSince(t0)))")
            }
        }
        exit(0)
    }
    // 마우스가 올라간 모양이 찍히지 않게, 마우스와 먼 쪽에 창을 띄운다.
    let screen = NSScreen.main!.frame, mouse = NSEvent.mouseLocation
    let spot = NSPoint(x: mouse.x < screen.midX ? screen.maxX - 500 : screen.minX + 100, y: mouse.y < screen.midY ? screen.maxY - 900 : screen.minY + 100)
    for (name, make, history, menu) in all where only == nil || name == only {
        let model = make()
        for (mode, ap) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            let host = NSHostingView(rootView: PanelView(model: model, showsHistory: history, showsMenu: menu))
            let size = host.fittingSize
            // 바탕화면 뒤에 숨겨 띄운 창을 macOS 화면 캡처로 찍는다. 흐림·채도 같은 효과까지 실제 창과 똑같이 나온다.
            let win = KeyPanel(contentRect: .init(origin: spot, size: size), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
            win.appearance = NSAppearance(named: ap)
            win.isOpaque = false
            win.backgroundColor = .clear
            win.contentView = host
            win.hasShadow = false
            win.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopWindow)) - 1)
            win.makeKeyAndOrderFront(nil)
            RunLoop.main.run(until: Date() + 1.6)  // 커튼·달 움직임이 끝날 때까지
            let cap = Process()
            cap.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            cap.arguments = ["-x", "-o", "-l", "\(win.windowNumber)", "\(out)/\(name)-\(mode).png"]
            try! cap.run()
            cap.waitUntilExit()
            win.orderOut(nil)
        }
    }
}
