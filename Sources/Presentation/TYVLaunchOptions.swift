// Architecture: FunctionalCoreShell
// Layer: Presentation / Verification support
import Foundation

enum TYVLaunchOptions {
    static var shouldResetStateTYV: Bool {
        ProcessInfo.processInfo.arguments.contains("-tyvResetState")
    }

    static var shouldSeedDemoTYV: Bool {
        ProcessInfo.processInfo.arguments.contains("-tyvSeedDemo")
    }

    /// 仅用于本机自动化验证：清空偏好与本地文件，恢复首次启动状态。
    static func resetIfRequestedTYV() {
        guard shouldResetStateTYV else { return }
        if let identityTYV = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: identityTYV)
            UserDefaults.standard.synchronize()
        }
        if let supportTYV = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first,
           let identityTYV = Bundle.main.bundleIdentifier {
            try? FileManager.default.removeItem(at: supportTYV.appendingPathComponent(identityTYV, isDirectory: true))
        }
    }
}
