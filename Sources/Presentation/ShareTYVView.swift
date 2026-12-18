// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import UIKit
import Photos
import PDFKit

struct ShareTYVView: View {
    let documentTYV: RecordTYVDocument
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions

    @State private var exportTypeTYV = 0
    @State private var removeWatermarkTYV = false
    @State private var compressTYV = false
    @State private var qualityTYV = 90.0
    @State private var fileNameTYV = ""
    @State private var previewImageTYV: UIImage?
    @State private var shareItemsTYV: [Any] = []
    @State private var showShareTYV = false
    @State private var exportURLTYV: URL?
    @State private var showFileExportTYV = false
    @State private var secureSheetTYV = false
    @State private var pdfPasswordTYV = ""
    @State private var showPasswordErrorTYV = false
    @State private var passwordErrorTYV = ""
    @State private var messageTYV: String?
    @State private var showMessageTYV = false
    @State private var showPasswordFieldTYV = false
    @State private var showConfirmPasswordFieldTYV = false
    @State private var confirmPasswordTYV = ""
    @State private var isExportingTYV = false

    private var documentNameTYV: String {
        fileNameTYV.isEmpty ? defaultNameTYV : fileNameTYV
    }

    private var defaultNameTYV: String {
        documentTYV.name
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    previewTYV
                    nameEditorTYV
                    shareTypeTYV
                    optionsTYV
                    actionButtonsTYV
                    channelGridTYV
                }
                .padding(16)
            }
            .background(Color.tyvMainBackground.ignoresSafeArea())
            .navigationTitle("导出与分享")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("关闭") { onCloseTYV() } }
            }
        }
        .onAppear {
            fileNameTYV = PreferencesTYV.resolvedFileNameTYV(tagTYV: documentTYV.name)
            qualityTYV = Double(PreferencesTYV.pdfQualityTYV)
            loadPreviewTYV()
        }
        .sheet(isPresented: $showShareTYV) { ShareSheetTYV(itemsTYV: shareItemsTYV) }
        .sheet(isPresented: $secureSheetTYV) { securePDFSheetTYV }
        .sheet(isPresented: $showFileExportTYV) {
            if let exportURLTYV { FileExportTYV(urlTYV: exportURLTYV) }
        }
        .alert("提示", isPresented: $showMessageTYV) {
            Button("好", role: .cancel) {}
        } message: {
            Text(messageTYV ?? "")
        }
        .alert("密码错误", isPresented: $showPasswordErrorTYV) {
            Button("好", role: .cancel) {}
        } message: {
            Text(passwordErrorTYV)
        }
        .overlay {
            if isExportingTYV {
                TYVBusyOverlay(titleTYV: "正在生成文件...", subtitleTYV: "即将完成")
            }
        }
        .tyvPaywallCover()
    }

    private var previewTYV: some View {
        VStack(spacing: 8) {
            if let previewImageTYV {
                Image(uiImage: previewImageTYV)
                    .resizable().aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .shadow(color: .black.opacity(0.12), radius: 6, y: 2)
            } else {
                RoundedRectangle(cornerRadius: 10).fill(Color.tyvCellBackground)
                    .frame(height: 180)
                    .overlay(ProgressView())
            }
            Text("\(documentTYV.pageCountTYV) 页 · \(exportTypeTYV == 0 ? "PDF" : "图片")")
                .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .tyvCard(strokeTYV: false)
    }

    private var nameEditorTYV: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("文件名").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
            TextField("输入文件名", text: $fileNameTYV)
                .font(.system(size: 13))
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color.tyvCellBackground))
        }
        .padding(12)
        .tyvCard(strokeTYV: false)
    }

    private var shareTypeTYV: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("分享格式").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
            Picker("分享 PDF 或图片", selection: $exportTypeTYV) {
                Text("PDF").tag(0)
                Text("图片").tag(1)
            }
            .pickerStyle(.segmented)
            .onChange(of: exportTypeTYV) { _ in
                UserDefaults.standard.set(exportTypeTYV == 0 ? "pdf" : "image", forKey: "share_type")
            }
        }
        .padding(12)
        .tyvCard(strokeTYV: false)
    }

    private var optionsTYV: some View {
        VStack(spacing: 12) {
            HStack {
                Text("图片质量").font(.system(size: 13, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                Slider(value: $qualityTYV, in: 30...100, step: 10).tint(Color.tyvPrimary)
                Text("\(Int(qualityTYV))")
                    .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary).frame(width: 28)
            }
            Toggle(isOn: Binding(get: { removeWatermarkTYV }, set: { newValueTYV in
                if newValueTYV && !subscriptionTYV.isPremiumTYV {
                    actionsTYV.requirePremiumTYV(sourceTYV: "watermark") {
                        removeWatermarkTYV = true
                    }
                } else {
                    removeWatermarkTYV = newValueTYV
                }
            })) {
                HStack(spacing: 6) {
                    Text("移除水印").font(.system(size: 13)).foregroundStyle(Color.tyvTextPrimary)
                    Image(systemName: "crown.fill").font(.system(size: 9)).foregroundStyle(Color.tyvPrimary)
                }
            }
            .tint(Color.tyvPrimary)
            Toggle(isOn: $compressTYV) {
                Text("压缩文件").font(.system(size: 13)).foregroundStyle(Color.tyvTextPrimary)
            }
            .tint(Color.tyvPrimary)
            Toggle(isOn: Binding(get: { !pdfPasswordTYV.isEmpty }, set: { newValueTYV in
                if newValueTYV { secureSheetTYV = true } else { pdfPasswordTYV = ""; confirmPasswordTYV = "" }
            })) {
                Text("安全 PDF（设置打开密码）").font(.system(size: 13)).foregroundStyle(Color.tyvTextPrimary)
            }
            .tint(Color.tyvPrimary)
        }
        .padding(12)
        .tyvCard(strokeTYV: false)
    }

    private var actionButtonsTYV: some View {
        VStack(spacing: 10) {
            Button {
                exportTYV(pdfTYV: exportTypeTYV == 0)
            } label: {
                Text(exportTypeTYV == 0 ? "分享 PDF" : "分享图片")
            }
            .buttonStyle(TYVPrimaryButtonStyle())
            Button {
                exportTYV(pdfTYV: true)
            } label: {
                Text("预览 PDF")
            }
            .buttonStyle(TYVPrimaryButtonStyle(filledTYV: false))
            .disabled(isExportingTYV)
        }
    }

    private var channelGridTYV: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("分享渠道").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4), spacing: 10) {
                channelTYV("保存到相册", "photo") { saveToAlbumTYV() }
                channelTYV("保存到文件", "folder") { saveToFilesTYV() }
                channelTYV("打印", "printer") { printTYV() }
                channelTYV("邮件", "envelope") { openSchemeTYV("mailto:") }
                channelTYV("信息", "message") { openSchemeTYV("sms:") }
                channelTYV("WhatsApp", "phone.bubble") { openSchemeTYV("whatsapp://send?text=") }
                channelTYV("更多", "square.and.arrow.up") { exportTYV(pdfTYV: exportTypeTYV == 0) }
                channelTYV("安全 PDF", "lock.doc") { secureSheetTYV = true }
            }
        }
        .padding(12)
        .tyvCard(strokeTYV: false)
    }

    private func channelTYV(_ titleTYV: String, _ iconTYV: String, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            VStack(spacing: 6) {
                Image(systemName: iconTYV).font(.system(size: 19)).foregroundStyle(Color.tyvPrimary)
                Text(titleTYV).font(.system(size: 10)).foregroundStyle(Color.tyvTextPrimary).lineLimit(1)
            }
            .frame(maxWidth: .infinity).frame(height: 58)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color.tyvCellBackground))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func loadPreviewTYV() {
        guard let firstPageTYV = documentTYV.pages.first else { return }
        Task {
            let imageTYV = await Task.detached(priority: .utility) { () -> UIImage? in
                guard let renderedTYV = ImageTYVRenderer.renderPageTYV(pageTYV: firstPageTYV) else { return nil }
                return ImageTYVRenderer.downsampledTYV(renderedTYV, maxPixelTYV: 600)
            }.value
            previewImageTYV = imageTYV
        }
    }

    private func makeOptionsTYV(compressedTYV: Bool) -> PDFTYVOptions {
        var optionsTYV = PDFTYVOptions(
            paperNameTYV: PreferencesTYV.paperNameTYV,
            pagePositionTYV: documentTYV.pagingPositionTYV,
            startPageTYV: documentTYV.startPageNumberTYV,
            marginsTYV: documentTYV.pagingMarginsTYV,
            includePageNumbersTYV: true,
            watermarkTextTYV: "",
            imageScaleTYV: (compressedTYV ? 0.5 : 1.0) * qualityTYV / 100.0,
            pdfQualityTYV: qualityTYV / 100.0,
            passwordTYV: pdfPasswordTYV.isEmpty ? nil : pdfPasswordTYV,
            pageModeTYV: documentTYV.pagingModeTYV
        )
        optionsTYV.imageScaleTYV = max(0.2, optionsTYV.imageScaleTYV)
        return optionsTYV
    }

    private func processedPagesTYV() -> [RecordTYVPage] {
        var pagesTYV = documentTYV.pages
        if removeWatermarkTYV {
            for indexTYV in pagesTYV.indices {
                pagesTYV[indexTYV].overlays.removeAll { $0.kind == .watermark }
            }
        }
        return pagesTYV
    }

    nonisolated static func buildPDFFileTYV(pagesTYV: [RecordTYVPage], optionsTYV: PDFTYVOptions, nameTYV: String) -> URL? {
        guard let dataTYV = ImageTYVRenderer.makePDFTYV(pagesTYV: pagesTYV, optionsTYV: optionsTYV) else {
            return nil
        }
        let safeNameTYV = nameTYV.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: ".")
        let urlTYV = TYVLocations.exportDirectoryURL.appendingPathComponent("\(safeNameTYV).pdf")
        do {
            try dataTYV.write(to: urlTYV, options: .atomic)
            return urlTYV
        } catch {
            return nil
        }
    }

    nonisolated static func buildImageFilesTYV(pagesTYV: [RecordTYVPage], nameTYV: String, qualityTYV: Double) -> [URL] {
        var urlsTYV: [URL] = []
        let safeNameTYV = nameTYV.replacingOccurrences(of: "/", with: "-").replacingOccurrences(of: ":", with: ".")
        for (indexTYV, pageTYV) in pagesTYV.enumerated() {
            guard let imageTYV = ImageTYVRenderer.renderPageTYV(pageTYV: pageTYV) else { continue }
            let downsampledTYV = ImageTYVRenderer.downsampledTYV(imageTYV, maxPixelTYV: 2200 * qualityTYV / 100.0)
            if let urlTYV = try? ImageTYVRenderer.writeImageTYV(downsampledTYV, fileNameTYV: "\(safeNameTYV)_\(indexTYV + 1).jpg", qualityTYV: qualityTYV / 100.0) {
                urlsTYV.append(urlTYV)
            }
        }
        return urlsTYV
    }

    private func buildPDFTYV(compressedTYV: Bool) -> URL? {
        Self.buildPDFFileTYV(pagesTYV: processedPagesTYV(), optionsTYV: makeOptionsTYV(compressedTYV: compressedTYV), nameTYV: documentNameTYV)
    }

    private func buildImagesTYV() -> [URL] {
        var urlsTYV: [URL] = []
        for (indexTYV, pageTYV) in documentTYV.pages.enumerated() {
            guard let imageTYV = ImageTYVRenderer.renderPageTYV(pageTYV: pageTYV) else { continue }
            let downsampledTYV = ImageTYVRenderer.downsampledTYV(imageTYV, maxPixelTYV: 2200 * qualityTYV / 100.0)
            if let urlTYV = try? ImageTYVRenderer.writeImageTYV(downsampledTYV, fileNameTYV: "\(documentNameTYV)_\(indexTYV + 1).jpg", qualityTYV: qualityTYV / 100.0) {
                urlsTYV.append(urlTYV)
            }
        }
        return urlsTYV
    }

    private func exportTYV(pdfTYV: Bool) {
        guard !isExportingTYV else { return }
        isExportingTYV = true
        let pagesTYV = processedPagesTYV()
        let optionsTYV = makeOptionsTYV(compressedTYV: compressTYV)
        let nameTYV = documentNameTYV
        let qualityTYV = qualityTYV
        let compressedTYV = compressTYV
        Task {
            let resultTYV: [URL]
            if pdfTYV {
                let urlTYV = await Task.detached(priority: .userInitiated) {
                    Self.buildPDFFileTYV(pagesTYV: pagesTYV, optionsTYV: optionsTYV, nameTYV: nameTYV)
                }.value
                resultTYV = urlTYV.map { [$0] } ?? []
            } else {
                resultTYV = await Task.detached(priority: .userInitiated) {
                    Self.buildImageFilesTYV(pagesTYV: pagesTYV, nameTYV: nameTYV, qualityTYV: qualityTYV)
                }.value
            }
            isExportingTYV = false
            if resultTYV.isEmpty {
                messageTYV = "导出失败，请稍后重试"
                showMessageTYV = true
            } else {
                shareItemsTYV = resultTYV
                showShareTYV = true
                if pdfTYV && compressedTYV { modelTYV.showToastTYV("PDF 已压缩！") }
            }
        }
    }

    private func saveToAlbumTYV() {
        actionsTYV.requirePremiumTYV(sourceTYV: "share") {
            Task {
                let imagesTYV = documentTYV.pages.compactMap { ImageTYVRenderer.renderPageTYV(pageTYV: $0) }
                guard !imagesTYV.isEmpty else { return }
                var statusTYV = PHPhotoLibrary.authorizationStatus(for: .addOnly)
                if statusTYV == .notDetermined {
                    _ = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
                    statusTYV = PHPhotoLibrary.authorizationStatus(for: .addOnly)
                }
                guard statusTYV == .authorized || statusTYV == .limited else {
                    messageTYV = "没有相册写入权限，请在系统设置中允许添加照片。"
                    showMessageTYV = true
                    return
                }
                do {
                    try await PHPhotoLibrary.shared().performChanges {
                        for imageTYV in imagesTYV { PHAssetChangeRequest.creationRequestForAsset(from: imageTYV) }
                    }
                    messageTYV = "已保存到相册"
                } catch {
                    messageTYV = "保存失败：\(error.localizedDescription)"
                }
                showMessageTYV = true
            }
        }
    }

    private func saveToFilesTYV() {
        actionsTYV.requirePremiumTYV(sourceTYV: "share") {
            if let urlTYV = buildPDFTYV(compressedTYV: compressTYV) {
                exportURLTYV = urlTYV
                showFileExportTYV = true
            }
        }
    }

    private func printTYV() {
        guard let urlTYV = buildPDFTYV(compressedTYV: false), let documentTYV = PDFDocument(url: urlTYV) else { return }
        let printInfoTYV = UIPrintInfo.printInfo()
        printInfoTYV.outputType = .general
        printInfoTYV.jobName = documentNameTYV
        let controllerTYV = UIPrintInteractionController.shared
        controllerTYV.printInfo = printInfoTYV
        controllerTYV.printingItem = urlTYV
        controllerTYV.present(animated: true)
        _ = documentTYV
    }

    private func openSchemeTYV(_ schemeTYV: String) {
        actionsTYV.requirePremiumTYV(sourceTYV: "share") {
            guard let urlTYV = URL(string: schemeTYV) else { return }
            UIApplication.shared.open(urlTYV)
        }
    }

    private var securePDFSheetTYV: some View {
        NavigationStack {
            Form {
                Section("打开密码") {
                    HStack {
                        if showPasswordFieldTYV {
                            TextField("设置密码", text: $pdfPasswordTYV)
                        } else {
                            SecureField("设置密码", text: $pdfPasswordTYV)
                        }
                        Button { showPasswordFieldTYV.toggle() } label: {
                            Image(systemName: showPasswordFieldTYV ? "eye.slash" : "eye")
                        }
                    }
                }
                Section("确认密码") {
                    HStack {
                        if showConfirmPasswordFieldTYV {
                            TextField("再次输入密码", text: $confirmPasswordTYV)
                        } else {
                            SecureField("再次输入密码", text: $confirmPasswordTYV)
                        }
                        Button { showConfirmPasswordFieldTYV.toggle() } label: {
                            Image(systemName: showConfirmPasswordFieldTYV ? "eye.slash" : "eye")
                        }
                    }
                }
            }
            .navigationTitle("安全 PDF")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { secureSheetTYV = false } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("确认") {
                        if pdfPasswordTYV.isEmpty {
                            passwordErrorTYV = "请输入有效密码。"
                            showPasswordErrorTYV = true
                        } else if pdfPasswordTYV != confirmPasswordTYV {
                            passwordErrorTYV = "两次密码不一致"
                            showPasswordErrorTYV = true
                        } else {
                            secureSheetTYV = false
                        }
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

// MARK: - 系统分享 / 文件导出

struct ShareSheetTYV: UIViewControllerRepresentable {
    let itemsTYV: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: itemsTYV, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct FileExportTYV: UIViewControllerRepresentable {
    let urlTYV: URL

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        UIDocumentPickerViewController(forExporting: [urlTYV], asCopy: true)
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}
}

// MARK: - 拆分 / 合并

struct SplitTYVView: View {
    let documentTYV: RecordTYVDocument
    let onCloseTYV: () -> Void
    @State private var rangeStartTYV = "1"
    @State private var rangeEndTYV = "1"
    @State private var selectedTypeTYV = 0
    @State private var messageTYV: String?
    @State private var shareItemsTYV: [Any] = []
    @State private var showShareTYV = false
    @State private var showRangeTYV = false

    private let typesTYV = ["全部页面单独拆分", "每 2 页拆分", "每 5 页拆分", "按区间拆分", "拆分为单页 PDF"]

    var body: some View {
        NavigationStack {
            List {
                Section("拆分方式") {
                    ForEach(Array(typesTYV.enumerated()), id: \.offset) { indexTYV, titleTYV in
                        Button {
                            selectedTypeTYV = indexTYV
                            if indexTYV == 3 { showRangeTYV = true }
                        } label: {
                            HStack {
                                Text(titleTYV).foregroundStyle(Color.tyvTextPrimary)
                                Spacer()
                                if selectedTypeTYV == indexTYV { Image(systemName: "checkmark").foregroundStyle(Color.tyvPrimary) }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                if selectedTypeTYV == 3 {
                    Section("区间") {
                        TextField("起始页", text: $rangeStartTYV).keyboardType(.numberPad)
                        TextField("结束页", text: $rangeEndTYV).keyboardType(.numberPad)
                    }
                }
                if let messageTYV {
                    Section { Text(messageTYV).font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary) }
                }
                Section {
                    Button("开始拆分") { splitTYV() }
                        .foregroundStyle(Color.tyvPrimary)
                }
            }
            .navigationTitle("拆分文档")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { onCloseTYV() } } }
        }
        .sheet(isPresented: $showShareTYV) { ShareSheetTYV(itemsTYV: shareItemsTYV) }
    }

    private func splitTYV() {
        let pagesTYV = documentTYV.pages
        guard !pagesTYV.isEmpty else { return }
        var groupsTYV: [[RecordTYVPage]] = []
        switch selectedTypeTYV {
        case 0, 4:
            groupsTYV = pagesTYV.map { [$0] }
        case 1:
            groupsTYV = stride(from: 0, to: pagesTYV.count, by: 2).map { Array(pagesTYV[$0..<min($0 + 2, pagesTYV.count)]) }
        case 2:
            groupsTYV = stride(from: 0, to: pagesTYV.count, by: 5).map { Array(pagesTYV[$0..<min($0 + 5, pagesTYV.count)]) }
        default:
            let startTYV = max((Int(rangeStartTYV) ?? 1) - 1, 0)
            let endTYV = min(max(Int(rangeEndTYV) ?? pagesTYV.count, startTYV + 1), pagesTYV.count)
            groupsTYV = [Array(pagesTYV[startTYV..<endTYV])]
        }
        var urlsTYV: [URL] = []
        for (indexTYV, groupTYV) in groupsTYV.enumerated() {
            let optionsTYV = PDFTYVOptions(paperNameTYV: PreferencesTYV.paperNameTYV, includePageNumbersTYV: false)
            if let dataTYV = ImageTYVRenderer.makePDFTYV(pagesTYV: groupTYV, optionsTYV: optionsTYV) {
                let urlTYV = TYVLocations.exportDirectoryURL.appendingPathComponent("\(documentTYV.name)_split_\(indexTYV + 1).pdf")
                if (try? dataTYV.write(to: urlTYV, options: .atomic)) != nil { urlsTYV.append(urlTYV) }
            }
        }
        if urlsTYV.isEmpty {
            messageTYV = "拆分失败，请稍后重试"
        } else {
            messageTYV = "PDF 拆分完成！"
            shareItemsTYV = urlsTYV
            showShareTYV = true
        }
    }
}

struct MergeTYVView: View {
    let sourceDocumentTYV: RecordTYVDocument
    let onCloseTYV: () -> Void
    @EnvironmentObject private var modelTYV: AppTYVModel
    @State private var selectedIDsTYV: Set<UUID> = []
    @State private var messageTYV: String?
    @State private var shareItemsTYV: [Any] = []
    @State private var showShareTYV = false

    private var candidatesTYV: [RecordTYVDocument] {
        modelTYV.snapshotTYV.storedTYVRecords.filter { !$0.isFolder && $0.id != sourceDocumentTYV.id }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("选择要合并的文档") {
                    ForEach(candidatesTYV) { documentTYV in
                        Button {
                            if selectedIDsTYV.contains(documentTYV.id) { selectedIDsTYV.remove(documentTYV.id) } else { selectedIDsTYV.insert(documentTYV.id) }
                        } label: {
                            HStack {
                                Image(systemName: selectedIDsTYV.contains(documentTYV.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(Color.tyvPrimary)
                                Text(documentTYV.name).foregroundStyle(Color.tyvTextPrimary)
                                Spacer()
                                Text("\(documentTYV.pageCountTYV) 页").font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                if let messageTYV {
                    Section { Text(messageTYV).font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary) }
                }
                Section {
                    Button("合并文档") { mergeTYV() }
                        .foregroundStyle(Color.tyvPrimary)
                }
            }
            .navigationTitle("合并文档")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { onCloseTYV() } } }
        }
        .sheet(isPresented: $showShareTYV) { ShareSheetTYV(itemsTYV: shareItemsTYV) }
    }

    private func mergeTYV() {
        guard !selectedIDsTYV.isEmpty else {
            messageTYV = "合并失败，请重试"
            return
        }
        var pagesTYV = sourceDocumentTYV.pages
        for idTYV in selectedIDsTYV {
            if let documentTYV = modelTYV.documentTYV(idTYV: idTYV) {
                pagesTYV.append(contentsOf: documentTYV.pages)
            }
        }
        let optionsTYV = PDFTYVOptions(paperNameTYV: PreferencesTYV.paperNameTYV, includePageNumbersTYV: false)
        guard let dataTYV = ImageTYVRenderer.makePDFTYV(pagesTYV: pagesTYV, optionsTYV: optionsTYV) else {
            messageTYV = "合并文档时出错"
            return
        }
        let urlTYV = TYVLocations.exportDirectoryURL.appendingPathComponent("合并文档_\(Int(Date().timeIntervalSince1970)).pdf")
        if (try? dataTYV.write(to: urlTYV, options: .atomic)) != nil {
            messageTYV = "文档合并成功"
            shareItemsTYV = [urlTYV]
            showShareTYV = true
            Task {
                var mergedTYV = sourceDocumentTYV
                mergedTYV.pages = pagesTYV
                mergedTYV.name = "合并文档 \(mergedTYV.name)"
                _ = await modelTYV.updateDocumentTYV(mergedTYV)
            }
        } else {
            messageTYV = "合并文档时出错"
        }
    }
}

// MARK: - 压缩

struct CompressTYVView: View {
    let documentTYV: RecordTYVDocument
    let onCloseTYV: () -> Void
    @EnvironmentObject private var modelTYV: AppTYVModel
    @State private var isWorkingTYV = false
    @State private var messageTYV: String?
    @State private var shareItemsTYV: [Any] = []
    @State private var showShareTYV = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "arrow.down.doc")
                    .font(.system(size: 44, weight: .light)).foregroundStyle(Color.tyvPrimary)
                Text("压缩文档").font(.system(size: 20, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
                Text(documentTYV.isCompressed ? "该文档已经压缩过，可再次生成更适合分享的版本。" : "将页面图像降采样并重新生成 PDF，保留原始文档。")
                    .font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                    .multilineTextAlignment(.center)
                Button("开始压缩") { compressTYV() }
                    .buttonStyle(TYVPrimaryButtonStyle())
                    .padding(.horizontal, 30)
                if let messageTYV {
                    Text(messageTYV).font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                }
                Spacer()
            }
            .padding(24)
            .navigationTitle("压缩 / 转换")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { onCloseTYV() } } }
            .overlay {
                if isWorkingTYV { TYVBusyOverlay(titleTYV: "正在压缩文档...", subtitleTYV: "即将完成") }
            }
        }
        .sheet(isPresented: $showShareTYV) { ShareSheetTYV(itemsTYV: shareItemsTYV) }
    }

    private func compressTYV() {
        guard !isWorkingTYV else { return }
        isWorkingTYV = true
        let pagesTYV = documentTYV.pages
        let nameTYV = documentTYV.name
        Task {
            let urlTYV = await Task.detached(priority: .userInitiated) { () -> URL? in
                var optionsTYV = PDFTYVOptions(paperNameTYV: PreferencesTYV.paperNameTYV, includePageNumbersTYV: false)
                optionsTYV.imageScaleTYV = 0.5
                optionsTYV.pdfQualityTYV = 0.5
                guard let dataTYV = ImageTYVRenderer.makePDFTYV(pagesTYV: pagesTYV, optionsTYV: optionsTYV) else { return nil }
                let targetTYV = TYVLocations.exportDirectoryURL.appendingPathComponent("\(nameTYV)_compressed.pdf")
                do {
                    try dataTYV.write(to: targetTYV, options: .atomic)
                    return targetTYV
                } catch {
                    return nil
                }
            }.value
            isWorkingTYV = false
            if let urlTYV {
                var updatedTYV = documentTYV
                updatedTYV.isCompressed = true
                _ = await modelTYV.updateDocumentTYV(updatedTYV)
                shareItemsTYV = [urlTYV]
                showShareTYV = true
                messageTYV = "PDF 已压缩！"
            } else {
                messageTYV = "压缩失败，请稍后重试"
            }
        }
    }
}
