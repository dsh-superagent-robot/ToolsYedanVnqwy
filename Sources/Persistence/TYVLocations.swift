// Architecture: FunctionalCoreShell
// Layer: Data
import Foundation

enum TYVLocations {
    static var supportDirectoryURL: URL {
        let baseTYV = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        let identityTYV = Bundle.main.bundleIdentifier ?? "ToolsYedanVnqwy"
        let folderTYV = baseTYV.appendingPathComponent(identityTYV, isDirectory: true)
        try? FileManager.default.createDirectory(at: folderTYV, withIntermediateDirectories: true)
        return folderTYV
    }

    static var snapshotURL: URL { supportDirectoryURL.appendingPathComponent("plan-m-records.json") }
    static var pagesDirectoryURL: URL { supportDirectoryURL.appendingPathComponent("pages", isDirectory: true) }
    static var qrHistoryURL: URL { supportDirectoryURL.appendingPathComponent("qr-history.json") }
    static var chatHistoryURL: URL { supportDirectoryURL.appendingPathComponent("chat-history.json") }
    static var exportDirectoryURL: URL {
        let urlTYV = FileManager.default.temporaryDirectory.appendingPathComponent("ToolsYedanExport", isDirectory: true)
        try? FileManager.default.createDirectory(at: urlTYV, withIntermediateDirectories: true)
        return urlTYV
    }

    static func pageImageURL(fileName: String) -> URL {
        pagesDirectoryURL.appendingPathComponent(fileName)
    }
}
