// Architecture: FunctionalCoreShell
// Layer: Presentation / Application
import Foundation
import UIKit
import SwiftUI
import PDFKit

struct PaywallTYVRequest: Identifiable {
    let id = UUID()
    var sourceTYV: String
    var pendingActionTYV: (() -> Void)?
}

@MainActor
final class AppTYVModel: ObservableObject {
    @Published var snapshotTYV = RecordsTYVSnapshot()
    @Published var loadedTYV = false
    @Published var busyTYV = false
    @Published var busyTitleTYV = ""
    @Published var busySubtitleTYV = ""
    @Published var errorMessageTYV: String?
    @Published var toastMessageTYV: String?
    @Published var searchTextTYV = ""
    @Published var isSearchingTYV = false
    @Published var sortOptionTYV: RecordTYVSortOption
    @Published var tagFilterTYV: String?
    @Published var selectedIDsTYV: Set<UUID> = []
    @Published var isSelectingTYV = false
    @Published var invoiceRefreshTYV = 0
    @Published var paywallRequestTYV: PaywallTYVRequest?
    @Published var lastPayloadRefreshTYV = 0

    let featureTYV: any FeatureTYVAPI
    let fileStoreTYV: RecordTYVFileStore

    private let toastQueueTYV = DispatchQueue.main
    private var consumedRequestIDsTYV: Set<UUID> = []

    init(featureTYV: any FeatureTYVAPI, fileStoreTYV: RecordTYVFileStore) {
        self.featureTYV = featureTYV
        self.fileStoreTYV = fileStoreTYV
        self.sortOptionTYV = RecordTYVSortOption(rawValue: UserDefaults.standard.integer(forKey: "sort_option")) ?? .dateDescending
    }

    // MARK: - 读取与提交

    func loadTYV() async {
        do {
            snapshotTYV = try await featureTYV.loadTYVSnapshot()
            loadedTYV = true
            garbageCollectTYV()
        } catch {
            errorMessageTYV = error.localizedDescription
        }
    }

    private func garbageCollectTYV() {
        var referencedTYV = Set<String>()
        for document in snapshotTYV.storedTYVRecords {
            for page in document.pages { referencedTYV.insert(page.imageFileName) }
            for page in document.pages {
                for overlay in page.overlays {
                    if let fileName = overlay.imageFileName { referencedTYV.insert(fileName) }
                }
            }
        }
        Task { await fileStoreTYV.garbageCollectTYV(referencedTYV: referencedTYV) }
    }

    @discardableResult
    func applyTYV(_ change: RecordsTYVChange) async -> Bool {
        guard !busyTYV else {
            errorMessageTYV = AppTYVError.operationTYVBusy.localizedDescription
            return false
        }
        busyTYV = true
        errorMessageTYV = nil
        defer { busyTYV = false }
        do {
            snapshotTYV = try await featureTYV.applyTYVEdit(change)
            invoiceRefreshTYV += 1
            return true
        } catch {
            errorMessageTYV = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            return false
        }
    }

    func showToastTYV(_ message: String) {
        toastMessageTYV = message
        let currentMessageTYV = message
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2.2))
            if self.toastMessageTYV == currentMessageTYV { self.toastMessageTYV = nil }
        }
    }

    func withProgressTYV(titleTYV: String = "正在准备文档...", subtitleTYV: String = "即将完成", _ operation: @escaping @MainActor () async -> Void) {
        busyTitleTYV = titleTYV
        busySubtitleTYV = subtitleTYV
        busyTYV = true
        Task { @MainActor in
            await operation()
            self.busyTYV = false
        }
    }

    // MARK: - 文档与文件夹

    func documentsTYV(parentTYV: UUID? = nil) -> [RecordTYVDocument] {
        let baseTYV: [RecordTYVDocument]
        if isSearchingTYV || !searchTextTYV.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            baseTYV = snapshotTYV.searchTYV(queryTYV: searchTextTYV, sortTYV: sortOptionTYV)
        } else {
            baseTYV = snapshotTYV.storedTYVRecords.filter { $0.parentID == parentTYV }
        }
        let filteredTYV = tagFilterTYV.map { tagTYV in
            baseTYV.filter { $0.tags.contains(tagTYV) }
        } ?? baseTYV
        return EditTYVRules.sortTYVDocuments(filteredTYV, byTYV: sortOptionTYV)
    }

    func folderDocumentsTYV(parentTYV: UUID) -> [RecordTYVDocument] {
        let baseTYV = snapshotTYV.storedTYVRecords.filter { $0.parentID == parentTYV }
        let filteredTYV = tagFilterTYV.map { tagTYV in baseTYV.filter { $0.tags.contains(tagTYV) } } ?? baseTYV
        return EditTYVRules.sortTYVDocuments(filteredTYV, byTYV: sortOptionTYV)
    }

    func documentTYV(idTYV: UUID) -> RecordTYVDocument? {
        snapshotTYV.documentTYV(idTYV: idTYV)
    }

    func createFolderTYV(nameTYV: String, parentTYV: UUID? = nil) async {
        let trimmedTYV = nameTYV.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTYV.isEmpty else {
            errorMessageTYV = "File Name cannot be empty!"
            return
        }
        let folderTYV = RecordTYVDocument(name: trimmedTYV, tags: [], parentID: parentTYV, isFolder: true)
        await applyTYV(.saveTYVRecord(folderTYV))
    }

    func renameDocumentTYV(_ documentTYV: RecordTYVDocument, toTYV nameTYV: String) async {
        let trimmedTYV = nameTYV.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTYV.isEmpty else {
            errorMessageTYV = "File Name cannot be empty!"
            return
        }
        var updatedTYV = documentTYV
        updatedTYV.name = trimmedTYV
        updatedTYV.updatedAt = Date()
        await applyTYV(.saveTYVRecord(updatedTYV))
    }

    func deleteDocumentsTYV(_ idsTYV: [UUID]) async {
        let filesTYV = idsTYV.flatMap { idTYV -> [String] in
            guard let documentTYV = documentTYV(idTYV: idTYV) else { return [] }
            return documentTYV.pages.map(\.imageFileName)
        }
        if await applyTYV(.deleteTYVRecords(idsTYV)) {
            await fileStoreTYV.removeImagesTYV(fileNames: filesTYV)
            selectedIDsTYV.subtract(idsTYV)
        }
    }

    func moveDocumentsTYV(_ idsTYV: [UUID], toTYV parentTYV: UUID?) async {
        await applyTYV(.moveTYVRecords(idsTYV, parentTYVID: parentTYV))
    }

    func toggleLockTYV(_ documentTYV: RecordTYVDocument) async {
        var updatedTYV = documentTYV
        updatedTYV.isLocked.toggle()
        updatedTYV.updatedAt = Date()
        await applyTYV(.saveTYVRecord(updatedTYV))
    }

    func updateDocumentTYV(_ documentTYV: RecordTYVDocument) async -> Bool {
        var updatedTYV = documentTYV
        updatedTYV.updatedAt = Date()
        return await applyTYV(.saveTYVRecord(updatedTYV))
    }

    func updatePagesTYV(documentIDTYV: UUID, pagesTYV: [RecordTYVPage]) async -> Bool {
        await applyTYV(.replaceTYVPages(documentTYVID: documentIDTYV, pagesTYV: pagesTYV))
    }

    func addTagTYV(_ nameTYV: String) async {
        let trimmedTYV = nameTYV.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedTYV.isEmpty else {
            errorMessageTYV = "标签名不能为空！"
            return
        }
        await applyTYV(.addTYVTag(RecordTYVTag(name: trimmedTYV)))
    }

    func deleteTagTYV(_ nameTYV: String) async {
        guard let tagTYV = snapshotTYV.storedTYVTags.first(where: { $0.name == nameTYV }) else { return }
        await applyTYV(.deleteTYVTag(tagTYV.id))
        if tagFilterTYV == nameTYV { tagFilterTYV = nil }
    }

    // MARK: - 新文档与导入

    func savePageImageTYV(_ imageTYV: UIImage) async -> String? {
        do {
            return try await fileStoreTYV.writeImageTYV(image: imageTYV, preferredNameTYV: "\(UUID().uuidString).jpg")
        } catch {
            errorMessageTYV = error.localizedDescription
            return nil
        }
    }

    func createBlankDocumentTYV() async {
        let formatTYV = UIGraphicsImageRendererFormat()
        formatTYV.scale = 1
        formatTYV.opaque = true
        let sizeTYV = CGSize(width: 595, height: 842)
        let imageTYV = UIGraphicsImageRenderer(size: sizeTYV, format: formatTYV).image { contextTYV in
            UIColor.white.setFill()
            contextTYV.fill(CGRect(origin: .zero, size: sizeTYV))
        }
        await createDocumentFromImagesTYV([imageTYV], nameTYV: defaultDocumentNameTYV(), fromGalleryTYV: false, openEditorTYV: false)
    }

    func createDocumentFromImagesTYV(_ imagesTYV: [UIImage], nameTYV: String? = nil, fromGalleryTYV: Bool = true, openEditorTYV: Bool = false) async {
        guard !imagesTYV.isEmpty else { return }
        var pagesTYV: [RecordTYVPage] = []
        var writtenTYV: [String] = []
        for imageTYV in imagesTYV {
            guard let fileNameTYV = await savePageImageTYV(imageTYV) else {
                for name in writtenTYV { await fileStoreTYV.removeImageTYV(fileName: name) }
                return
            }
            writtenTYV.append(fileNameTYV)
            pagesTYV.append(RecordTYVPage(
                imageFileName: fileNameTYV,
                originalFileName: fileNameTYV,
                cropPoints: EditTYVRules.defaultQuadTYV(fromGalleryTYV: fromGalleryTYV)
            ))
        }
        let documentTYV = RecordTYVDocument(name: nameTYV ?? defaultDocumentNameTYV(), pages: pagesTYV)
        if !(await applyTYV(.saveTYVRecord(documentTYV))) {
            for name in writtenTYV { await fileStoreTYV.removeImageTYV(fileName: name) }
        }
    }

    func importImageFilesTYV(urlsTYV: [URL], intoDocumentTYV documentIDTYV: UUID? = nil) async {
        var imagesTYV: [UIImage] = []
        for urlTYV in urlsTYV {
            let scopedTYV = urlTYV.startAccessingSecurityScopedResource()
            defer { if scopedTYV { urlTYV.stopAccessingSecurityScopedResource() } }
            if urlTYV.pathExtension.lowercased() == "pdf", let pdfTYV = PDFDocument(url: urlTYV) {
                for indexTYV in 0..<pdfTYV.pageCount {
                    guard let pageTYV = pdfTYV.page(at: indexTYV) else { continue }
                    let boundsTYV = pageTYV.bounds(for: .mediaBox)
                    let scaleTYV = max(1, 1600 / max(boundsTYV.width, 1))
                    let sizeTYV = CGSize(width: boundsTYV.width * scaleTYV, height: boundsTYV.height * scaleTYV)
                    let formatTYV = UIGraphicsImageRendererFormat()
                    formatTYV.scale = 1
                    formatTYV.opaque = true
                    let imageTYV = UIGraphicsImageRenderer(size: sizeTYV, format: formatTYV).image { contextTYV in
                        UIColor.white.setFill()
                        contextTYV.fill(CGRect(origin: .zero, size: sizeTYV))
                        contextTYV.cgContext.translateBy(x: 0, y: sizeTYV.height)
                        contextTYV.cgContext.scaleBy(x: scaleTYV, y: -scaleTYV)
                        pageTYV.draw(with: .mediaBox, to: contextTYV.cgContext)
                    }
                    imagesTYV.append(imageTYV)
                }
            } else if let dataTYV = try? Data(contentsOf: urlTYV), let imageTYV = UIImage(data: dataTYV) {
                imagesTYV.append(imageTYV)
            } else if let imageTYV = UIImage(contentsOfFile: urlTYV.path) {
                imagesTYV.append(imageTYV)
            }
        }
        if imagesTYV.isEmpty {
            errorMessageTYV = "导入失败：无法读取所选文件"
            return
        }
        if let documentIDTYV, let documentTYV = self.documentTYV(idTYV: documentIDTYV) {
            var documentTYV = documentTYV
            for imageTYV in imagesTYV {
                guard let fileNameTYV = await savePageImageTYV(imageTYV) else { return }
                documentTYV.pages.append(RecordTYVPage(imageFileName: fileNameTYV, originalFileName: fileNameTYV, cropPoints: RecordTYVPoint.unitSquare))
            }
            await updateDocumentTYV(documentTYV)
        } else {
            await createDocumentFromImagesTYV(imagesTYV, fromGalleryTYV: false)
        }
    }

    func defaultDocumentNameTYV() -> String {
        let formatterTYV = DateFormatter()
        formatterTYV.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return "扫描文档 \(formatterTYV.string(from: Date()))"
    }

    // MARK: - 付费墙与拦截

    func requestPremiumTYV(sourceTYV: String, pendingActionTYV: (() -> Void)? = nil) {
        paywallRequestTYV = PaywallTYVRequest(sourceTYV: sourceTYV, pendingActionTYV: pendingActionTYV)
    }

    func clearPaywallTYV() {
        paywallRequestTYV = nil
    }

    /// 付费墙关闭：无论是否购买，待续接动作只在购买/恢复成功分支执行，且每个请求只执行一次。
    func takePendingActionTYV(requestIDTYV: UUID, isPremiumTYV: Bool) -> (() -> Void)? {
        guard isPremiumTYV,
              let requestTYV = paywallRequestTYV, requestTYV.id == requestIDTYV,
              !consumedRequestIDsTYV.contains(requestIDTYV) else { return nil }
        consumedRequestIDsTYV.insert(requestIDTYV)
        paywallRequestTYV = nil
        return requestTYV.pendingActionTYV
    }

    func finishPaywallSuccessTYV(requestTYV: PaywallTYVRequest, isPremiumTYV: Bool) {
        paywallRequestTYV = nil
        guard isPremiumTYV, let actionTYV = requestTYV.pendingActionTYV else { return }
        if consumedRequestIDsTYV.insert(requestTYV.id).inserted {
            actionTYV()
        }
    }
}
