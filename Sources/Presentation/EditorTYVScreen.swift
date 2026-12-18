// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import UIKit
import Photos

enum EditorTYVTool: String, CaseIterable, Identifiable {
    case crop, filter, eraser, signature, text, watermark, ocr, reorder
    case rotate, retake, overlay, askAI, share, saveAlbum, addPage, paging

    var id: String { rawValue }

    var titleTYV: String {
        switch self {
        case .crop: "裁剪"
        case .filter: "滤镜"
        case .eraser: "橡皮擦"
        case .signature: "签名"
        case .text: "文字"
        case .watermark: "水印"
        case .ocr: "识别文字"
        case .reorder: "重排"
        case .rotate: "旋转"
        case .retake: "重拍"
        case .overlay: "编辑"
        case .askAI: "Ask AI"
        case .share: "分享"
        case .saveAlbum: "存相册"
        case .addPage: "加页"
        case .paging: "分页排版"
        }
    }

    var iconTYV: String {
        switch self {
        case .crop: "crop"
        case .filter: "camera.filters"
        case .eraser: "eraser"
        case .signature: "signature"
        case .text: "textformat"
        case .watermark: "drop.fill"
        case .ocr: "text.viewfinder"
        case .reorder: "rectangle.3.group"
        case .rotate: "rotate.right"
        case .retake: "arrow.triangle.2.circlepath.camera"
        case .overlay: "square.on.square"
        case .askAI: "sparkles"
        case .share: "square.and.arrow.up"
        case .saveAlbum: "photo.badge.arrow.down"
        case .addPage: "plus.rectangle.on.rectangle"
        case .paging: "doc.text.below.ecg"
        }
    }

    var premiumTYV: Bool {
        switch self {
        case .ocr, .signature, .eraser, .overlay, .watermark: true
        default: false
        }
    }
}

struct EditorTYVScreen: View {
    let documentIDTYV: UUID
    let startPageIndexTYV: Int
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions

    @State private var pageIndexTYV = 0
    @State private var renderedImageTYV: UIImage?
    @State private var isRenderingTYV = true
    @State private var activeToolTYV: EditorTYVTool?
    @State private var showShareTYV = false
    @State private var showAddConfirmTYV = false
    @State private var showAddPhotoTYV = false
    @State private var showAddCameraTYV = false
    @State private var showRetakeTYV = false
    @State private var showDeletePageConfirmTYV = false
    @State private var deletePageIndexTYV = 0
    @State private var showSaveAlbumMessageTYV = false
    @State private var saveAlbumMessageTYV = ""
    @State private var godModeDarkTYV = false
    @State private var showAskAITYV = false

    private var documentTYV: RecordTYVDocument? {
        modelTYV.documentTYV(idTYV: documentIDTYV)
    }

    private var currentPageTYV: RecordTYVPage? {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return nil }
        return documentTYV.pages[pageIndexTYV]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let documentTYV, !documentTYV.pages.isEmpty {
                VStack(spacing: 0) {
                    headerTYV(documentTYV)
                    pageCanvasTYV
                    thumbnailStripTYV(documentTYV)
                    toolbarTYV
                }
            } else {
                VStack(spacing: 14) {
                    TYVEmptyView(iconTYV: "doc.text", titleTYV: "文档没有页面", subtitleTYV: "返回首页重新导入或扫描")
                    Button("返回") { onCloseTYV() }
                        .buttonStyle(TYVPrimaryButtonStyle())
                        .padding(.horizontal, 40)
                }
            }
        }
        .preferredColorScheme(godModeDarkTYV ? .dark : .light)
        .onAppear {
            pageIndexTYV = min(max(startPageIndexTYV, 0), max((documentTYV?.pages.count ?? 1) - 1, 0))
            if actionsTYV.editorStartOCRTYV {
                actionsTYV.editorStartOCRTYV = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    startOCRTYV()
                }
            }
        }
        .task(id: renderTokenTYV) {
            await renderCurrentPageTYV()
        }
        .fullScreenCover(item: $activeToolTYV) { toolTYV in
            toolDestinationTYV(toolTYV)
                .environmentObject(modelTYV)
                .environmentObject(subscriptionTYV)
                .environmentObject(actionsTYV)
        }
        .fullScreenCover(isPresented: $showAskAITYV) {
            AskAITYVView(initialSourceTYV: .document) { showAskAITYV = false }
                .environmentObject(modelTYV)
                .environmentObject(subscriptionTYV)
                .environmentObject(actionsTYV)
        }
        .sheet(isPresented: $showShareTYV) {
            if let documentTYV {
                ShareTYVView(documentTYV: documentTYV, onCloseTYV: { showShareTYV = false })
                    .environmentObject(modelTYV)
                    .environmentObject(subscriptionTYV)
                    .environmentObject(actionsTYV)
            }
        }
        .sheet(isPresented: $showAddPhotoTYV) {
            PhotoLibraryPickerTYV(maxSelectionTYV: 10) { imagesTYV in
                showAddPhotoTYV = false
                Task { await appendImagesTYV(imagesTYV) }
            } onCancelTYV: { showAddPhotoTYV = false }
        }
        .fullScreenCover(isPresented: $showAddCameraTYV) {
            ScannerTYVView(modeTYV: .single) { imagesTYV in
                showAddCameraTYV = false
                Task { await appendImagesTYV(imagesTYV) }
            } onCancelTYV: { showAddCameraTYV = false }
        }
        .fullScreenCover(isPresented: $showRetakeTYV) {
            ScannerTYVView(modeTYV: .single) { imagesTYV in
                showRetakeTYV = false
                Task { await replaceCurrentPageTYV(withTYV: imagesTYV.first) }
            } onCancelTYV: { showRetakeTYV = false }
        }
        .alert("加页", isPresented: $showAddConfirmTYV) {
            Button("从相册选择") { showAddPhotoTYV = true }
            Button("拍摄新页面") { showAddCameraTYV = true }
            Button("取消", role: .cancel) {}
        } message: {
            Text("新页面将插入到当前页之后。")
        }
        .alert("删除页面", isPresented: $showDeletePageConfirmTYV) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) { deletePageTYV(atTYV: deletePageIndexTYV) }
        } message: {
            Text("删除后无法恢复，确定要删除吗？")
        }
        .alert("提示", isPresented: $showSaveAlbumMessageTYV) {
            Button("好", role: .cancel) {}
        } message: {
            Text(saveAlbumMessageTYV)
        }
        .tyvPaywallCover()
    }

    private var renderTokenTYV: String {
        "\(pageIndexTYV)-\(modelTYV.invoiceRefreshTYV)-\(documentTYV?.pages.count ?? 0)-\(renderedSeedTYV)"
    }

    private var renderedSeedTYV: Int {
        guard let pageTYV = currentPageTYV else { return 0 }
        return pageTYV.overlays.count * 1000 + pageTYV.eraseStrokes.count * 100 + pageTYV.rotation
            + Int(pageTYV.brightness) + Int(pageTYV.contrast) + pageTYV.filterID.count
    }

    private func headerTYV(_ documentTYV: RecordTYVDocument) -> some View {
        HStack(spacing: 12) {
            Button { onCloseTYV() } label: {
                Image(systemName: "chevron.left").font(.system(size: 18, weight: .semibold)).foregroundStyle(.white)
                    .frame(width: 38, height: 38).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            VStack(alignment: .leading, spacing: 1) {
                Text(documentTYV.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white).lineLimit(1)
                Text("第 \(pageIndexTYV + 1) / \(documentTYV.pages.count) 页")
                    .font(.system(size: 10)).foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Button { godModeDarkTYV.toggle() } label: {
                Image(systemName: godModeDarkTYV ? "sun.max" : "moon").foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            Button { showShareTYV = true } label: {
                Image(systemName: "square.and.arrow.up").foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            Button { onCloseTYV() } label: {
                Text("完成").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("tyv.editor.done")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.black)
    }

    private var pageCanvasTYV: some View {
        GeometryReader { geometryTYV in
            ZStack {
                Color.black
                if let renderedImageTYV {
                    Image(uiImage: renderedImageTYV)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: geometryTYV.size.width - 24, height: geometryTYV.size.height - 12)
                        .contentShape(Rectangle())
                        .onTapGesture(count: 2) {
                            activeToolTYV = .overlay
                        }
                } else if isRenderingTYV {
                    ProgressView().tint(.white)
                }
                if let pageTYV = currentPageTYV, !pageTYV.overlays.isEmpty {
                    VStack {
                        Spacer()
                        HStack(spacing: 10) {
                            ForEach(pageTYV.overlays) { overlayTYV in
                                Text(overlayTYV.kind == .signature || overlayTYV.kind == .imageSignature ? "签名" : (overlayTYV.text.isEmpty ? "图层" : overlayTYV.text))
                                    .font(.system(size: 10))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 8).padding(.vertical, 4)
                                    .background(Capsule().fill(Color.white.opacity(0.18)))
                            }
                        }
                        .padding(.bottom, 8)
                    }
                }
            }
        }
    }

    private func thumbnailStripTYV(_ documentTYV: RecordTYVDocument) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(Array(documentTYV.pages.enumerated()), id: \.element.id) { indexTYV, pageTYV in
                    ZStack(alignment: .topTrailing) {
                        Button {
                            pageIndexTYV = indexTYV
                            isRenderingTYV = true
                        } label: {
                            VStack(spacing: 4) {
                                PageThumbnailTYV(pageTYV: pageTYV)
                                    .frame(width: 48, height: 62)
                                    .clipShape(RoundedRectangle(cornerRadius: 5))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 5)
                                            .stroke(indexTYV == pageIndexTYV ? Color.tyvPrimary : Color.white.opacity(0.2),
                                                    lineWidth: indexTYV == pageIndexTYV ? 2 : 0.5)
                                    )
                                Text("\(indexTYV + 1)").font(.system(size: 9)).foregroundStyle(indexTYV == pageIndexTYV ? Color.tyvPrimary : .white.opacity(0.6))
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        Button {
                            deletePageIndexTYV = indexTYV
                            showDeletePageConfirmTYV = true
                        } label: {
                            Image(systemName: "xmark.circle.fill").font(.system(size: 12)).foregroundStyle(.white)
                                .background(Circle().fill(Color.black.opacity(0.65)))
                        }
                        .buttonStyle(.plain)
                        .offset(x: 5, y: -5)
                    }
                }
                Button { showAddConfirmTYV = true } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "plus").font(.system(size: 20)).foregroundStyle(Color.tyvPrimary)
                        Text("加页").font(.system(size: 8)).foregroundStyle(.white.opacity(0.6))
                    }
                    .frame(width: 48, height: 62)
                    .background(RoundedRectangle(cornerRadius: 5).stroke(Color.white.opacity(0.25), lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
        }
        .background(Color.black)
    }

    private var toolbarTYV: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 4) {
                ForEach(EditorTYVTool.allCases) { toolTYV in
                    Button {
                        handleToolTYV(toolTYV)
                    } label: {
                        VStack(spacing: 5) {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: toolTYV.iconTYV)
                                    .font(.system(size: 18, weight: .regular))
                                    .foregroundStyle(.white)
                                    .frame(width: 38, height: 30)
                                if toolTYV.premiumTYV && !subscriptionTYV.isPremiumTYV {
                                    Image(systemName: "crown.fill")
                                        .font(.system(size: 8))
                                        .foregroundStyle(Color.tyvPrimary)
                                        .offset(x: 5, y: -2)
                                }
                            }
                            Text(toolTYV.titleTYV).font(.system(size: 9)).foregroundStyle(.white.opacity(0.75)).lineLimit(1)
                        }
                        .frame(width: 56)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
        }
        .background(Color.black)
    }

    @ViewBuilder
    private func toolDestinationTYV(_ toolTYV: EditorTYVTool) -> some View {
        switch toolTYV {
        case .crop:
            CropTYVView(documentIDTYV: documentIDTYV, pageIndexTYV: pageIndexTYV) { activeToolTYV = nil }
        case .filter:
            FilterTYVView(documentIDTYV: documentIDTYV, pageIndexTYV: pageIndexTYV) { activeToolTYV = nil }
        case .eraser:
            EraserTYVView(documentIDTYV: documentIDTYV, pageIndexTYV: pageIndexTYV) { activeToolTYV = nil }
        case .text:
            TextOverlayTYVView(documentIDTYV: documentIDTYV, pageIndexTYV: pageIndexTYV) { activeToolTYV = nil }
        case .signature:
            SignatureTYVView(documentIDTYV: documentIDTYV, pageIndexTYV: pageIndexTYV) { activeToolTYV = nil }
        case .watermark:
            WatermarkTYVView(documentIDTYV: documentIDTYV) { activeToolTYV = nil }
        case .ocr:
            OCRTYVView(documentIDTYV: documentIDTYV, pageIndexTYV: pageIndexTYV) { activeToolTYV = nil }
        case .reorder:
            ReorderTYVView(documentIDTYV: documentIDTYV) { activeToolTYV = nil }
        case .paging:
            PagingTYVView(documentIDTYV: documentIDTYV) { activeToolTYV = nil }
        case .overlay:
            OverlayEditTYVView(documentIDTYV: documentIDTYV, pageIndexTYV: pageIndexTYV) { activeToolTYV = nil }
        default:
            EmptyView()
        }
    }

    private func handleToolTYV(_ toolTYV: EditorTYVTool) {
        switch toolTYV {
        case .rotate:
            rotateCurrentPageTYV()
        case .retake:
            showRetakeTYV = true
        case .askAI:
            activeToolTYV = nil
            showAskAITYV = true
        case .share:
            showShareTYV = true
        case .saveAlbum:
            actionsTYV.requirePremiumTYV(sourceTYV: "share") {
                Task { await savePagesToAlbumTYV() }
            }
        case .addPage:
            showAddConfirmTYV = true
        default:
            if toolTYV.premiumTYV && !subscriptionTYV.isPremiumTYV && (toolTYV == .signature || toolTYV == .eraser || toolTYV == .overlay || toolTYV == .watermark) {
                actionsTYV.requirePremiumTYV(sourceTYV: "tool_\(toolTYV.rawValue)") {
                    activeToolTYV = toolTYV
                }
            } else if toolTYV == .ocr {
                startOCRTYV()
            } else {
                activeToolTYV = toolTYV
            }
        }
    }

    private func startOCRTYV() {
        if !subscriptionTYV.isPremiumTYV && PreferencesTYV.ocrUsedCountTYV >= 3 {
            actionsTYV.requirePremiumTYV(sourceTYV: "limit") {
                activeToolTYV = .ocr
            }
            return
        }
        activeToolTYV = .ocr
    }

    private func renderCurrentPageTYV() async {
        guard let pageTYV = currentPageTYV else {
            renderedImageTYV = nil
            isRenderingTYV = false
            return
        }
        isRenderingTYV = true
        let imageTYV = await Task.detached(priority: .userInitiated) { () -> UIImage? in
            ImageTYVRenderer.renderPageTYV(pageTYV: pageTYV, includeOverlaysTYV: true)
        }.value
        renderedImageTYV = imageTYV
        isRenderingTYV = false
    }

    private func rotateCurrentPageTYV() {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return }
        var pagesTYV = documentTYV.pages
        pagesTYV[pageIndexTYV].rotation = (pagesTYV[pageIndexTYV].rotation + 90) % 360
        Task { await modelTYV.updatePagesTYV(documentIDTYV: documentIDTYV, pagesTYV: pagesTYV) }
    }

    private func deletePageTYV(atTYV indexTYV: Int) {
        guard let documentTYV, documentTYV.pages.indices.contains(indexTYV) else { return }
        var pagesTYV = documentTYV.pages
        let removedTYV = pagesTYV.remove(at: indexTYV)
        Task {
            if await modelTYV.updatePagesTYV(documentIDTYV: documentIDTYV, pagesTYV: pagesTYV) {
                await modelTYV.fileStoreTYV.removeImageTYV(fileName: removedTYV.imageFileName)
                pageIndexTYV = min(indexTYV, max(pagesTYV.count - 1, 0))
            }
        }
    }

    private func appendImagesTYV(_ imagesTYV: [UIImage]) async {
        guard let documentTYV, !imagesTYV.isEmpty else { return }
        var pagesTYV = documentTYV.pages
        var newPagesTYV: [RecordTYVPage] = []
        for imageTYV in imagesTYV {
            guard let fileNameTYV = await modelTYV.savePageImageTYV(imageTYV) else { return }
            newPagesTYV.append(RecordTYVPage(imageFileName: fileNameTYV, originalFileName: fileNameTYV, cropPoints: RecordTYVPoint.unitSquare))
        }
        let insertIndexTYV = min(pageIndexTYV + 1, pagesTYV.count)
        pagesTYV.insert(contentsOf: newPagesTYV, at: insertIndexTYV)
        if await modelTYV.updatePagesTYV(documentIDTYV: documentTYV.id, pagesTYV: pagesTYV) {
            pageIndexTYV = insertIndexTYV
            modelTYV.showToastTYV("已添加 \(newPagesTYV.count) 页")
        }
    }

    private func replaceCurrentPageTYV(withTYV imageTYV: UIImage?) async {
        guard let imageTYV, let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return }
        guard let fileNameTYV = await modelTYV.savePageImageTYV(imageTYV) else { return }
        var pagesTYV = documentTYV.pages
        let oldFileTYV = pagesTYV[pageIndexTYV].imageFileName
        pagesTYV[pageIndexTYV].imageFileName = fileNameTYV
        pagesTYV[pageIndexTYV].originalFileName = fileNameTYV
        pagesTYV[pageIndexTYV].cropPoints = RecordTYVPoint.unitSquare
        pagesTYV[pageIndexTYV].rotation = 0
        if await modelTYV.updatePagesTYV(documentIDTYV: documentTYV.id, pagesTYV: pagesTYV) {
            await modelTYV.fileStoreTYV.removeImageTYV(fileName: oldFileTYV)
            modelTYV.showToastTYV("已重拍当前页")
        }
    }

    private func savePagesToAlbumTYV() async {
        guard let documentTYV else { return }
        let statusTYV = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        if statusTYV == .notDetermined {
            _ = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        }
        let currentTYV = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        guard currentTYV == .authorized || currentTYV == .limited else {
            saveAlbumMessageTYV = "没有相册写入权限，请在系统设置中允许添加照片。"
            showSaveAlbumMessageTYV = true
            return
        }
        var imagesTYV: [UIImage] = []
        for pageTYV in documentTYV.pages {
            if let imageTYV = ImageTYVRenderer.renderPageTYV(pageTYV: pageTYV) {
                imagesTYV.append(imageTYV)
            }
        }
        guard !imagesTYV.isEmpty else { return }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                for imageTYV in imagesTYV {
                    PHAssetChangeRequest.creationRequestForAsset(from: imageTYV)
                }
            }
            saveAlbumMessageTYV = "已保存 \(imagesTYV.count) 张图片到相册。"
        } catch {
            saveAlbumMessageTYV = "保存失败：\(error.localizedDescription)"
        }
        showSaveAlbumMessageTYV = true
    }
}

struct PageThumbnailTYV: View {
    let pageTYV: RecordTYVPage
    @State private var imageTYV: UIImage?

    var body: some View {
        ZStack {
            Color.tyvGridBackground
            if let imageTYV {
                Image(uiImage: imageTYV).resizable().aspectRatio(contentMode: .fill)
            } else {
                Image(systemName: "doc.text").foregroundStyle(Color.tyvArrow)
            }
        }
        .task(id: pageTYV.imageFileName + pageTYV.filterID + "\(pageTYV.rotation)") {
            let loadedTYV = await Task.detached(priority: .utility) { () -> UIImage? in
                guard let imageTYV = ImageTYVRenderer.imageTYV(forTYVPage: pageTYV) else { return nil }
                return ImageTYVRenderer.downsampledTYV(imageTYV, maxPixelTYV: 140)
            }.value
            imageTYV = loadedTYV
        }
    }
}
