import AppKit
import Combine
import ServiceManagement
import SwiftUI

/// 메뉴 막대 아래에 뜨는 둥근 창. 바깥을 누르거나 Esc를 누르면 닫힌다.
final class FloatingPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override func cancelOperation(_ sender: Any?) {
        NotificationCenter.default.post(name: PanelView.escape, object: nil)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = AppModel(screen: BuiltInScreen(), store: FileStore())
    private var item: NSStatusItem!
    private var panel: FloatingPanel!
    /// 창 윗변의 화면 위치. 기록을 펼쳐 높이가 바뀌어도 윗변을 그대로 둔다.
    private var top: CGFloat = 0
    private var clickWatch: Any?
    private var watch: AnyCancellable?
    private var signals: [DispatchSourceSignal] = []

    func applicationDidFinishLaunching(_ n: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.target = self
        item.button?.action = #selector(togglePanel)
        makePanel()
        watch = model.$phase.sink { [weak self] in self?.showIcon($0) }
        signals = [SIGTERM, SIGINT].map { sig in
            signal(sig, SIG_IGN)
            let s = DispatchSource.makeSignalSource(signal: sig, queue: .main)
            s.setEventHandler { NSApp.terminate(nil) }
            s.resume()
            return s
        }
        model.start()
        // 다른 사본을 또 열면 그쪽은 바로 꺼지고, 여기서 창을 보여 준다.
        DistributedNotificationCenter.default().addObserver(forName: showRequest, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.showWindow() }
        }
        if !UserDefaults.standard.bool(forKey: "launchedBefore") {
            UserDefaults.standard.set(true, forKey: "launchedBefore")
            // 자동 실행은 묻지 않고 켜지 않는다. 창에서 직접 고르게 안내만 한다.
            model.showLoginHint()
            showWindow()
        }
    }

    /// 메뉴 막대 아이콘이 노치에 가려져도 앱을 다시 열면 창이 나온다.
    func applicationShouldHandleReopen(_ a: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showWindow()
        return false
    }

    func applicationWillTerminate(_ n: Notification) { model.shutDown() }

    private func makePanel() {
        let view = PanelView(model: model, quit: { NSApp.terminate(nil) }, close: { [weak self] in self?.hidePanel() })
        let h = NSHostingController(rootView: view)
        h.sizingOptions = .preferredContentSize
        let p = FloatingPanel(contentRect: .init(x: 0, y: 0, width: 354, height: 498), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        p.contentViewController = h
        p.isOpaque = false
        p.backgroundColor = .clear
        p.hasShadow = true
        p.level = .popUpMenu
        p.isFloatingPanel = true
        p.hidesOnDeactivate = false
        p.isReleasedWhenClosed = false
        p.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
        p.title = "커튼콜"
        p.canHide = false
        let nc = NotificationCenter.default
        nc.addObserver(forName: NSWindow.didResizeNotification, object: p, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.keepTop() }
        }
        // 팝오버처럼, 다른 앱으로 넘어가거나 공간·모니터가 바뀌면 닫는다.
        for (center, name, object) in [
            (nc, NSWindow.didResignKeyNotification, p as AnyObject?),
            (nc, NSApplication.didChangeScreenParametersNotification, nil),
            (NSWorkspace.shared.notificationCenter, NSWorkspace.activeSpaceDidChangeNotification, nil),
            (NSWorkspace.shared.notificationCenter, NSWorkspace.didActivateApplicationNotification, nil),
        ] {
            center.addObserver(forName: name, object: object, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.hidePanel() }
            }
        }
        panel = p
    }

    private func showIcon(_ phase: AppModel.Phase) {
        let closed = phase == .closed || phase == .screenOff || phase == .preview
        let label = phase == .screenOff ? "커튼콜, macOS가 내장 화면을 꺼 둠" : closed ? "커튼콜, 화면을 어둡게 함" : phase == .off ? "커튼콜, 꺼짐" : "커튼콜"
        // 디자인 가이드의 메뉴 막대용 커튼 그림. 없으면 시스템 기호를 쓴다.
        let image: NSImage?
        if let i = Bundle.main.image(forResource: closed ? "CurtainsClosedTemplate" : "CurtainsOpenTemplate") {
            i.size = NSSize(width: 20, height: 18)
            i.isTemplate = true
            i.accessibilityDescription = label
            image = i
        } else {
            image = NSImage(systemSymbolName: closed ? "curtains.closed" : "curtains.open", accessibilityDescription: label)
        }
        item.button?.image = image
        item.button?.appearsDisabled = phase == .off || phase == .unsupported
        item.button?.toolTip = label
    }

    @objc private func togglePanel() {
        if panel.isVisible { hidePanel(); return }
        guard let b = item.button, let w = b.window, let screen = w.screen else { showWindow(); return }
        let at = w.convertToScreen(b.convert(b.bounds, to: nil))
        present { size in
            let area = screen.visibleFrame
            let x = min(max(at.midX - size.width / 2, area.minX + 8), area.maxX - size.width - 8)
            return NSPoint(x: x, y: at.minY - 6)
        }
    }

    /// 아이콘이 안 보일 때는 화면 가운데 위쪽에 연다.
    private func showWindow() {
        if panel.isVisible { panel.makeKey(); return }
        present { size in
            let area = (NSScreen.main ?? NSScreen.screens[0]).visibleFrame
            return NSPoint(x: area.midX - size.width / 2, y: area.maxY - (area.height - size.height) / 3)
        }
    }

    /// 윗변 위치를 정해 창을 띄운다.
    private func present(topLeft: (NSSize) -> NSPoint) {
        model.refreshLoginItem()
        panel.layoutIfNeeded()
        let size = panel.contentViewController?.view.fittingSize ?? panel.frame.size
        let p = topLeft(size)
        top = p.y
        panel.setFrame(NSRect(x: p.x, y: p.y - size.height, width: size.width, height: size.height), display: true)
        panel.makeKeyAndOrderFront(nil)
        panel.invalidateShadow()
        if let c = clickWatch { NSEvent.removeMonitor(c) }
        clickWatch = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] _ in
            MainActor.assumeIsolated { self?.hidePanel() }
        }
    }

    private func keepTop() {
        guard panel.isVisible else { return }
        var f = panel.frame
        if abs(f.maxY - top) > 0.5 {
            f.origin.y = top - f.height
            panel.setFrameOrigin(f.origin)
        }
        panel.invalidateShadow()
    }

    private func hidePanel() {
        if let c = clickWatch { NSEvent.removeMonitor(c); clickWatch = nil }
        guard panel.isVisible else { return }
        panel.orderOut(nil)
        NotificationCenter.default.post(name: PanelView.hidden, object: nil)
    }
}

/// 이미 켜져 있는 커튼콜에게 창을 보여 달라고 보내는 알림
let showRequest = Notification.Name("local.curtaincall.show")

/// 먼저 켜진 커튼콜이 있는지. 둘이 같이 돌면 나중 것이 원래 밝기를 0%로 덮어쓸 수 있다.
/// 동시에 켜져도 둘 다 꺼지지 않게, 프로세스가 시작된 시각(같으면 프로세스 번호)이 앞선 쪽만 남긴다.
/// (실행 파일을 직접 띄우면 NSRunningApplication의 launchDate가 비어 있어서 커널이 적어 둔 시각을 쓴다.)
@MainActor func olderInstanceRunning() -> Bool {
    guard let id = Bundle.main.bundleIdentifier else { return false }
    // 방금 꺼져서 정보를 읽을 수 없는 프로세스는 없는 것으로 본다.
    func key(_ pid: pid_t) -> (Double, pid_t)? {
        var info = proc_bsdinfo()
        let size = Int32(MemoryLayout<proc_bsdinfo>.size)
        guard proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &info, size) == size else { return nil }
        return (Double(info.pbi_start_tvsec) + Double(info.pbi_start_tvusec) / 1_000_000, pid)
    }
    let me = getpid()
    guard let mine = key(me) else { return false }
    return NSRunningApplication.runningApplications(withBundleIdentifier: id).contains {
        guard $0.processIdentifier != me, !$0.isTerminated, let theirs = key($0.processIdentifier) else { return false }
        return theirs < mine
    }
}

let args = CommandLine.arguments
if args.contains("--status") {
    func pct(_ v: Float?) -> String { v.map { "\(Int(($0 * 100).rounded()))%" } ?? "없음" }
    print("화면 공유 접속: \(checkConnection().map { $0 ? "있음" : "없음" } ?? "확인 실패")")
    print("현재 밝기: \(pct(BuiltInScreen()?.read()))")
    print("기억 중인 원래 밝기: \(pct(FileStore().load()))")
    print("덮개: \(lidClosed().map { $0 ? "닫힘" : "열림" } ?? "없음")")
    print("자동 실행: \(SMAppService.mainApp.status == .enabled ? "켜짐" : "꺼짐")")
} else if args.contains("--restore") {
    // 앱이 꺼진 상태에서 남아 있는 원래 밝기를 되돌린다. 제거할 때 쓴다.
    let store = FileStore()
    guard store.load() != nil else { exit(0) }
    guard let screen = BuiltInScreen() else { exit(1) }
    exit(Dimmer(screen: screen, store: store, log: { print($0) }).restore() ? 0 : 1)
} else if args.contains("--unregister") {
    try? SMAppService.mainApp.unregister()
} else {
    MainActor.assumeIsolated {
        if olderInstanceRunning() {
            DistributedNotificationCenter.default().postNotificationName(showRequest, object: nil, userInfo: nil, deliverImmediately: true)
            FileHandle.standardError.write(Data("커튼콜이 이미 켜져 있어서 새로 켜지 않았어요.\n".utf8))
            exit(0)
        }
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }
}
