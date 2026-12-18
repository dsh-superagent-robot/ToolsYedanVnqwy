// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import PhotosUI
import UniformTypeIdentifiers
import UIKit
import PDFKit

struct ImportTYVSheet: View {
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @Environment(\.dismiss) private var dismissTYV

    @State private var showNewFolderTYV = false
    @State private var newFolderNameTYV = ""
    var body: some View {
        ZStack {
            Color.tyvPopupBackground.ignoresSafeArea()
            VStack(spacing: 18) {
                HStack {
                    Text("导入与新建").font(.system(size: 18, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                    Spacer()
                    TYVCloseButton { dismissTYV() }
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                    sourceCardTYV("相机", "camera.viewfinder") {
                        scheduleTYV { actionsTYV.openScannerTYV(mode: .single) }
                    }
                    sourceCardTYV("相册", "photo.on.rectangle.angled") {
                        scheduleTYV { showPhotoPickerTYV = true }
                    }
                    sourceCardTYV("文件", "folder") {
                        scheduleTYV { showFilePickerTYV = true }
                    }
                    sourceCardTYV("空白页", "doc.badge.plus", identifierTYV: "tyv.import.blank") {
                        scheduleTYV {
                            Task {
                                await modelTYV.createBlankDocumentTYV()
                                if let latestTYV = modelTYV.snapshotTYV.storedTYVRecords.filter({ !$0.isFolder }).max(by: { $0.date < $1.date }) {
                                    actionsTYV.openEditorTYV(documentTYV: latestTYV.id)
                                }
                            }
                        }
                    }
                    sourceCardTYV("新建文件夹", "folder.badge.plus") {
                        showNewFolderTYV = true
                    }
                    sourceCardTYV("新建标签", "tag") {
                        showNewTagTYV = true
                    }
                }
                .padding(.horizontal, 20)

                Text("相机与相册入口会根据设备可用性显示；新建文件夹受目录功能开关控制。")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.tyvTextSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                Spacer()
            }
        }
        .alert("新建文件夹", isPresented: $showNewFolderTYV) {
            TextField("请输入文件夹名称", text: $newFolderNameTYV)
            Button("取消", role: .cancel) { newFolderNameTYV = "" }
            Button("创建") {
                Task { await modelTYV.createFolderTYV(nameTYV: newFolderNameTYV) }
                newFolderNameTYV = ""
            }
        } message: {
            Text("新建一个文件夹用于整理文档")
        }
        .alert("标签", isPresented: $showNewTagTYV) {
            TextField("新建标签名称", text: $newTagNameTYV)
            Button("取消", role: .cancel) { newTagNameTYV = "" }
            Button("添加") {
                Task { await modelTYV.addTagTYV(newTagNameTYV) }
                newTagNameTYV = ""
            }
        } message: {
            Text("输入新标签名称")
        }
        .sheet(isPresented: $showPhotoPickerTYV) {
            PhotoLibraryPickerTYV(maxSelectionTYV: 20) { imagesTYV in
                showPhotoPickerTYV = false
                Task { await modelTYV.createDocumentFromImagesTYV(imagesTYV, fromGalleryTYV: true) }
            } onCancelTYV: { showPhotoPickerTYV = false }
        }
        .sheet(isPresented: $showFilePickerTYV) {
            DocumentFilePickerTYV { urlsTYV in
                showFilePickerTYV = false
                Task { await modelTYV.importImageFilesTYV(urlsTYV: urlsTYV) }
            } onCancelTYV: { showFilePickerTYV = false }
        }
    }

    @State private var showPhotoPickerTYV = false
    @State private var showFilePickerTYV = false
    @State private var showNewTagTYV = false
    @State private var newTagNameTYV = ""

    private func sourceCardTYV(_ titleTYV: String, _ iconTYV: String, identifierTYV: String = "", actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            VStack(spacing: 10) {
                Image(systemName: iconTYV)
                    .font(.system(size: 26, weight: .light))
                    .foregroundStyle(Color.tyvPrimary)
                Text(titleTYV).font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 92)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.tyvCardFill))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.tyvCardStroke, lineWidth: 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifierTYV)
    }

    /// 0.2 秒收起动画后再执行实际动作，与需求中的分发行为一致。
    private func scheduleTYV(_ actionTYV: @escaping () -> Void) {
        dismissTYV()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            actionTYV()
        }
    }
}

// MARK: - 系统相册选择器

struct PhotoLibraryPickerTYV: UIViewControllerRepresentable {
    let maxSelectionTYV: Int
    let onImagesTYV: ([UIImage]) -> Void
    let onCancelTYV: () -> Void

    func makeCoordinator() -> CoordinatorTYV {
        CoordinatorTYV(parentTYV: self)
    }

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var configurationTYV = PHPickerConfiguration(photoLibrary: .shared())
        configurationTYV.filter = .images
        configurationTYV.selectionLimit = maxSelectionTYV
        let pickerTYV = PHPickerViewController(configuration: configurationTYV)
        pickerTYV.delegate = context.coordinator
        return pickerTYV
    }

    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}

    final class CoordinatorTYV: NSObject, PHPickerViewControllerDelegate, @unchecked Sendable {
        let parentTYV: PhotoLibraryPickerTYV

        init(parentTYV: PhotoLibraryPickerTYV) {
            self.parentTYV = parentTYV
        }

        nonisolated(unsafe) private let lockTYV = NSLock()
        nonisolated(unsafe) private var loadedImagesTYV: [UIImage] = []
        nonisolated(unsafe) private var hadFailureTYV = false

        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            guard !results.isEmpty else {
                DispatchQueue.main.async { self.parentTYV.onCancelTYV() }
                return
            }
            let groupTYV = DispatchGroup()
            for resultTYV in results {
                let providerTYV = resultTYV.itemProvider
                guard providerTYV.canLoadObject(ofClass: UIImage.self) else {
                    lockTYV.lock(); hadFailureTYV = true; lockTYV.unlock()
                    continue
                }
                groupTYV.enter()
                providerTYV.loadObject(ofClass: UIImage.self) { [weak self] objectTYV, _ in
                    guard let self else { return }
                    self.lockTYV.lock()
                    if let imageTYV = objectTYV as? UIImage {
                        self.loadedImagesTYV.append(imageTYV)
                    } else {
                        self.hadFailureTYV = true
                    }
                    self.lockTYV.unlock()
                    groupTYV.leave()
                }
            }
            groupTYV.notify(queue: .main) { [weak self] in
                guard let self else { return }
                if self.hadFailureTYV && self.loadedImagesTYV.isEmpty {
                    self.parentTYV.onCancelTYV()
                } else {
                    self.parentTYV.onImagesTYV(self.loadedImagesTYV)
                }
            }
        }
    }
}

// MARK: - 系统文件选择器

struct DocumentFilePickerTYV: UIViewControllerRepresentable {
    let onURLsTYV: ([URL]) -> Void
    let onCancelTYV: () -> Void

    func makeCoordinator() -> CoordinatorTYV {
        CoordinatorTYV(onURLsTYV: onURLsTYV, onCancelTYV: onCancelTYV)
    }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let typesTYV: [UTType] = [.pdf, .image, .jpeg, .png]
        let pickerTYV = UIDocumentPickerViewController(forOpeningContentTypes: typesTYV, asCopy: true)
        pickerTYV.allowsMultipleSelection = true
        pickerTYV.delegate = context.coordinator
        return pickerTYV
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    final class CoordinatorTYV: NSObject, UIDocumentPickerDelegate {
        let onURLsTYV: ([URL]) -> Void
        let onCancelTYV: () -> Void

        init(onURLsTYV: @escaping ([URL]) -> Void, onCancelTYV: @escaping () -> Void) {
            self.onURLsTYV = onURLsTYV
            self.onCancelTYV = onCancelTYV
        }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            if urls.isEmpty { onCancelTYV() } else { onURLsTYV(urls) }
        }

        func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
            onCancelTYV()
        }
    }
}

// MARK: - 外部 URL 导入

@MainActor
enum ExternalImportTYVHandler {
    static func handleTYV(urlTYV: URL, modelTYV: AppTYVModel, extractTextTYV: Bool, actionsTYV: AppTYVActions) async {
        guard urlTYV.isFileURL else {
            // 非文件 URL：按深链处理，不产生文档。
            modelTYV.showToastTYV("无效的导入链接")
            return
        }
        let scopedTYV = urlTYV.startAccessingSecurityScopedResource()
        defer { if scopedTYV { urlTYV.stopAccessingSecurityScopedResource() } }
        let copyURLTYV = FileManager.default.temporaryDirectory.appendingPathComponent(urlTYV.lastPathComponent)
        try? FileManager.default.removeItem(at: copyURLTYV)
        do {
            try FileManager.default.copyItem(at: urlTYV, to: copyURLTYV)
        } catch {
            modelTYV.errorMessageTYV = "导入失败：\(error.localizedDescription)"
            return
        }
        await modelTYV.importImageFilesTYV(urlsTYV: [copyURLTYV])
        if extractTextTYV, let latestTYV = modelTYV.snapshotTYV.storedTYVRecords.filter({ !$0.isFolder }).max(by: { $0.date < $1.date }) {
            actionsTYV.openEditorTYV(documentTYV: latestTYV.id)
        }
    }
}
