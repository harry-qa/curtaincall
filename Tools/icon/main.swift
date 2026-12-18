// 앱 아이콘을 무대 그림으로 그린다: icon <저장할 png>
import AppKit
import SwiftUI

struct Icon: View {
    var body: some View {
        Stage(closed: 0.06, light: 1, laptopSize: 0.36)
            .frame(width: 824, height: 824)
            .clipShape(RoundedRectangle(cornerRadius: 186, style: .continuous))
            .shadow(color: .black.opacity(0.3), radius: 12, y: 10)
            .frame(width: 1024, height: 1024)
    }
}
MainActor.assumeIsolated {
    let r = ImageRenderer(content: Icon())
    let rep = NSBitmapImageRep(cgImage: r.cgImage!)
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
}
