import AppKit
import Combine
import ServiceManagement
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private let model = AppModel(screen: BuiltInScreen(), store: FileStore())
    private var item: NSStatusItem!
    private let popover = NSPopover()
    private var window: NSWindow?
    private var watch: AnyCancellable?
    private var signals: [DispatchSourceSignal] = []

    func applicationDidFinishLaunching(_ n: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.target = self
        item.button?.action = #selector(togglePopover)
        popover.behavior = .transient
        popover.contentViewController = host()
        watch = model.$phase.sink { [weak self] in self?.showIcon($0) }
        signals = [SIGTERM, SIGINT].map { sig in
            signal(sig, SIG_IGN)
            let s = DispatchSource.makeSignalSource(signal: sig, queue: .main)
            s.setEventHandler { NSApp.terminate(nil) }
            s.resume()
            return s
        }
        model.start()
        if !UserDefaults.standard.bool(forKey: "launchedBefore") {
            UserDefaults.standard.set(true, forKey: "launchedBefore")
            model.setOpensAtLogin(true)
            showWindow()
        }
    }

    /// 메뉴 막대 아이콘이 노치에 가려져도 앱을 다시 열면 창이 나온다.
    func applicationShouldHandleReopen(_ a: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showWindow()
        return false
    }

    func applicationWillTerminate(_ n: Notification) { model.shutDown() }

    private func host() -> NSHostingController<PanelView> {
        let h = NSHostingController(rootView: PanelView(model: model, quit: { NSApp.terminate(nil) }))
        h.sizingOptions = .preferredContentSize
        return h
    }

    private func showIcon(_ phase: AppModel.Phase) {
        let closed = phase == .closed || phase == .preview
        let label = closed ? "커튼콜, 화면을 어둡게 함" : phase == .off ? "커튼콜, 꺼짐" : "커튼콜"
        item.button?.image = NSImage(systemSymbolName: closed ? "curtains.closed" : "curtains.open", accessibilityDescription: label)
        item.button?.appearsDisabled = phase == .off || phase == .unsupported
        item.button?.toolTip = label
    }

    @objc private func togglePopover() {
        guard let b = item.button else { return }
        if popover.isShown { popover.performClose(nil); return }
        model.refreshLoginItem()
        popover.show(relativeTo: b.bounds, of: b, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }

    private func showWindow() {
        model.refreshLoginItem()
        if window == nil {
            let w = NSWindow(contentViewController: host())
            w.title = "커튼콜"
            w.styleMask = [.titled, .closable]
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }
}

let args = CommandLine.arguments
if args.contains("--status") {
    func pct(_ v: Float?) -> String { v.map { "\(Int(($0 * 100).rounded()))%" } ?? "없음" }
    print("화면 공유 접속: \(checkConnection().map { $0 ? "있음" : "없음" } ?? "확인 실패")")
    print("현재 밝기: \(pct(BuiltInScreen()?.read()))")
    print("기억 중인 원래 밝기: \(pct(FileStore().load()))")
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
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }
}
