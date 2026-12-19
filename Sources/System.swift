import CoreGraphics
import Foundation
import IOKit
import IOKit.pwr_mgt

/// 맥북 내장 화면. 공개된 밝기 API가 없어 macOS 내부 프레임워크를 쓴다.
final class BuiltInScreen: Screen {
    private typealias Get = @convention(c) (UInt32, UnsafeMutablePointer<Float>) -> Int32
    private typealias Set = @convention(c) (UInt32, Float) -> Int32
    private let get: Get
    private let set: Set

    init?() {
        guard let h = dlopen("/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices", RTLD_NOW),
              let g = dlsym(h, "DisplayServicesGetBrightness"),
              let s = dlsym(h, "DisplayServicesSetBrightness") else { return nil }
        get = unsafeBitCast(g, to: Get.self)
        set = unsafeBitCast(s, to: Set.self)
    }

    private var id: CGDirectDisplayID? {
        var ids = [CGDirectDisplayID](repeating: 0, count: 16)
        var n: UInt32 = 0
        guard CGGetOnlineDisplayList(16, &ids, &n) == .success else { return nil }
        return ids.prefix(Int(n)).first { CGDisplayIsBuiltin($0) != 0 }
    }

    func read() -> Float? {
        guard let id else { return nil }
        var v: Float = -1
        return get(id, &v) == 0 && (0...1).contains(v) ? v : nil
    }

    func write(_ v: Float) -> Bool {
        guard let id else { return false }
        return set(id, v) == 0
    }
}

/// 맥북 덮개가 닫혀 있는지. 덮개가 없는 Mac이거나 알 수 없으면 nil
func lidClosed() -> Bool? {
    let root = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
    guard root != 0 else { return nil }
    defer { IOObjectRelease(root) }
    return IORegistryEntryCreateCFProperty(root, "AppleClamshellState" as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() as? Bool
}

final class FileStore: Store {
    static let folder = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/CurtainCall")
    private let url = FileStore.folder.appendingPathComponent("original-brightness")

    func load() -> Float? {
        guard let s = try? String(contentsOf: url, encoding: .utf8),
              let v = Float(s.trimmingCharacters(in: .whitespacesAndNewlines)), (0...1).contains(v) else { return nil }
        return v
    }

    func save(_ v: Float?) -> Bool {
        do {
            if let v {
                try FileManager.default.createDirectory(at: Self.folder, withIntermediateDirectories: true)
                try String(v).write(to: url, atomically: true, encoding: .utf8)
            } else if FileManager.default.fileExists(atPath: url.path) {
                try FileManager.default.removeItem(at: url)
            }
            return true
        } catch { return false }
    }
}

/// 화면 공유로 들어온 접속이 있는지 확인한다. 확인에 실패하면 nil
/// macOS 27은 일반 앱에 TCP 연결 목록을 빈 채로 주기 때문에 netstat으로는 알 수 없다.
func checkConnection() -> Bool? {
    var out: Unmanaged<CFDictionary>?
    guard IOPMCopyAssertionsByProcess(&out) == kIOReturnSuccess else { return nil }
    // 표시가 하나도 없으면 성공이면서 목록을 주지 않는다.
    guard let list = out?.takeRetainedValue() else { return false }
    guard let byProcess = list as? [NSNumber: [[String: Any]]] else { return nil }
    return hasIncomingScreenSharing(assertions: byProcess.values.joined().map {
        ($0["Process Name"] as? String ?? "", $0[kIOPMAssertionTypeKey] as? String ?? "")
    })
}
