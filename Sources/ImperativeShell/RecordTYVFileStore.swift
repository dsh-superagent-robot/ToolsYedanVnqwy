// Architecture: FunctionalCoreShell
// Layer: Application / Data
import Foundation
import UIKit

/// 页面图像文件的拥有者，与快照分开存放；只负责写入、读取与清理，不做业务判断。
actor RecordTYVFileStore {
    let rootTYVURL: URL
    let pagesTYVURL: URL

    init(rootTYVURL: URL) {
        self.rootTYVURL = rootTYVURL
        self.pagesTYVURL = rootTYVURL.appendingPathComponent("pages", isDirectory: true)
        try? FileManager.default.createDirectory(at: pagesTYVURL, withIntermediateDirectories: true)
    }

    func imageURLTYV(fileName: String) -> URL {
        pagesTYVURL.appendingPathComponent(fileName)
    }

    func writeImageTYV(data: Data, preferredNameTYV: String? = nil) throws -> String {
        let fileNameTYV = preferredNameTYV ?? "\(UUID().uuidString).jpg"
        try data.write(to: pagesTYVURL.appendingPathComponent(fileNameTYV), options: .atomic)
        return fileNameTYV
    }

    func writeImageTYV(image: UIImage, qualityTYV: CGFloat = 0.92, preferredNameTYV: String? = nil) throws -> String {
        guard let dataTYV = image.jpegData(compressionQuality: qualityTYV) else { throw AppTYVError.imageTYVUnavailable }
        return try writeImageTYV(data: dataTYV, preferredNameTYV: preferredNameTYV)
    }

    func loadImageTYV(fileName: String) -> UIImage? {
        UIImage(contentsOfFile: pagesTYVURL.appendingPathComponent(fileName).path)
    }

    func removeImageTYV(fileName: String) {
        try? FileManager.default.removeItem(at: pagesTYVURL.appendingPathComponent(fileName))
    }

    func removeImagesTYV(fileNames: [String]) {
        for fileName in fileNames { removeImageTYV(fileName: fileName) }
    }

    /// 垃圾回收：保留快照仍引用的文件，删除其余文件。
    func garbageCollectTYV(referencedTYV: Set<String>) {
        guard let contentsTYV = try? FileManager.default.contentsOfDirectory(at: pagesTYVURL, includingPropertiesForKeys: nil) else { return }
        for urlTYV in contentsTYV where !referencedTYV.contains(urlTYV.lastPathComponent) {
            try? FileManager.default.removeItem(at: urlTYV)
        }
    }

    func temporaryURLTYV(fileName: String) -> URL {
        let directoryTYV = FileManager.default.temporaryDirectory.appendingPathComponent("ToolsYedanExport", isDirectory: true)
        try? FileManager.default.createDirectory(at: directoryTYV, withIntermediateDirectories: true)
        return directoryTYV.appendingPathComponent(fileName)
    }
}
