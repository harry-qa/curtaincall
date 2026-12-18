// 상태별 화면을 그림으로 저장한다(실제 밝기는 안 건드림): shots <폴더>
import AppKit
import SwiftUI

MainActor.assumeIsolated {
    _ = NSApplication.shared
    let now = Date()
    let v = [Visit(start: now - 9000, end: now - 4500), Visit(start: now - 90000, end: now - 89980), Visit(start: now - 400000, end: now - 397000)]
    let all: [(String, AppModel)] = [
        ("watching", .init(sample: .watching, brightness: 0.6)),
        ("closed", .init(sample: .closed, brightness: 0, original: 0.63, since: now - 1200, visits: v)),
        ("raised", .init(sample: .raised, brightness: 0.4, original: 0.63, since: now - 1200, visits: v)),
        ("failed", .init(sample: .failed, brightness: 0.6, since: now - 10, visits: v)),
        ("off", .init(sample: .off, brightness: 0.6, visits: v)),
    ]
    for (name, model) in all {
        for (mode, ap) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
            let host = NSHostingView(rootView: PanelView(model: model).environment(\.controlActiveState, .key).background(Color(nsColor: .windowBackgroundColor)))
            let win = NSWindow(contentRect: .init(origin: .init(x: -5000, y: -5000), size: host.fittingSize), styleMask: .borderless, backing: .buffered, defer: false)
            win.appearance = NSAppearance(named: ap)
            win.contentView = host
            win.orderFrontRegardless()
            RunLoop.main.run(until: Date() + 0.4)
            let rep = host.bitmapImageRepForCachingDisplay(in: host.bounds)!
            host.cacheDisplay(in: host.bounds, to: rep)
            try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "\(CommandLine.arguments[1])/\(name)-\(mode).png"))
            win.orderOut(nil)
        }
    }
}
