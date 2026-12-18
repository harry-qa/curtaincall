// DesignAssets/UI의 SVG 아이콘을 PDF로 바꾼다. macOS 14에서도 확실히 읽히게 PDF로 앱에 넣는다.
// 사용법: uiicons <DesignAssets/UI 폴더>
import AppKit

let dir = URL(fileURLWithPath: CommandLine.arguments[1])
for f in try! FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) where f.pathExtension == "svg" {
    guard let img = NSImage(contentsOf: f) else { fatalError("읽지 못함: \(f.lastPathComponent)") }
    var box = CGRect(origin: .zero, size: img.size)
    let out = f.deletingPathExtension().appendingPathExtension("pdf")
    let ctx = CGContext(out as CFURL, mediaBox: &box, nil)!
    ctx.beginPDFPage(nil)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    img.draw(in: box)
    NSGraphicsContext.restoreGraphicsState()
    ctx.endPDFPage()
    ctx.closePDF()
    print(out.lastPathComponent)
}
