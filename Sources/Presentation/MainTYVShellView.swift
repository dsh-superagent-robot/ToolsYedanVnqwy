// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import UIKit

struct MainTYVShellView: View {
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @State private var idScannedImagesTYV: [UIImage] = []
    @State private var showIDEditorTYV = false
    @State private var scanCompletionWorkTYV: DispatchWorkItem?

    var body: some View {
        Group {
            switch actionsTYV.tabTYV {
            case .home:
                PreviewTYVWorkspace()
            case .tools:
                ToolsTYVView()
            case .settings:
                SettingsTYVView()
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !actionsTYV.hidesTabBarTYV {
                VStack(spacing: 0) {
                    if actionsTYV.tabTYV == .home {
                        if modelTYV.isSelectingTYV {
                            HomeSelectionActionsTYV()
                        } else {
                            HomeQuickActionsTYV()
                        }
                    }
                    TYVTabBarView()
                }
                .background(Color.tyvMainBackground.ignoresSafeArea(edges: .bottom))
            }
        }
        .background(Color.tyvMainBackground.ignoresSafeArea())
        .sheet(isPresented: $actionsTYV.importSheetShownTYV) {
            ImportTYVSheet()
                .environmentObject(modelTYV)
                .environmentObject(subscriptionTYV)
                .environmentObject(actionsTYV)
                .presentationDetents([.height(400), .large])
                .presentationDragIndicator(.visible)
        }
        .fullScreenCover(isPresented: $actionsTYV.scannerShownTYV) {
            ScannerTYVView(modeTYV: actionsTYV.scannerModeTYV ?? .single) { imagesTYV in
                let modeTYV = actionsTYV.scannerModeTYV ?? .single
                actionsTYV.scannerShownTYV = false
                PreferencesTYV.freeScansUsedTYV += 1
                if modeTYV == .idCard || modeTYV == .passport {
                    idScannedImagesTYV = imagesTYV
                    showIDEditorTYV = true
                } else {
                    Task { @MainActor in
                        await modelTYV.createDocumentFromImagesTYV(imagesTYV, fromGalleryTYV: false)
                        if let documentTYV = modelTYV.snapshotTYV.storedTYVRecords
                            .filter({ !$0.isFolder })
                            .max(by: { $0.date < $1.date }) {
                            actionsTYV.openEditorTYV(documentTYV: documentTYV.id)
                        }
                    }
                }
            } onCancelTYV: {
                actionsTYV.scannerShownTYV = false
            }
            .environmentObject(modelTYV)
            .environmentObject(actionsTYV)
        }
        .fullScreenCover(isPresented: $actionsTYV.idSelectionShownTYV) {
            IDSelectionTYVView(modeSelectionTYV: { modeTYV in
                actionsTYV.idSelectionShownTYV = false
                actionsTYV.scannerModeTYV = modeTYV
                actionsTYV.scannerShownTYV = true
            }, cancelTYV: {
                actionsTYV.idSelectionShownTYV = false
            })
            .environmentObject(actionsTYV)
        }
        .fullScreenCover(isPresented: $showIDEditorTYV) {
            IDCardTYVView(modeTYV: actionsTYV.scannerModeTYV ?? .idCard, imagesTYV: idScannedImagesTYV) {
                showIDEditorTYV = false
            }
            .environmentObject(modelTYV)
            .environmentObject(actionsTYV)
        }
        .fullScreenCover(isPresented: editorBindingTYV) {
            if let documentIDTYV = actionsTYV.editorDocumentTYV {
                EditorTYVScreen(documentIDTYV: documentIDTYV, startPageIndexTYV: actionsTYV.editorStartPageTYV) {
                    actionsTYV.editorDocumentTYV = nil
                }
                .environmentObject(modelTYV)
                .environmentObject(subscriptionTYV)
                .environmentObject(actionsTYV)
            }
        }
        .fullScreenCover(isPresented: $actionsTYV.askAIShownTYV) {
            AskAITYVView(initialSourceTYV: actionsTYV.askAIInitialSourceTYV) {
                actionsTYV.askAIShownTYV = false
            }
            .environmentObject(modelTYV)
            .environmentObject(subscriptionTYV)
            .environmentObject(actionsTYV)
        }
        .fullScreenCover(isPresented: $actionsTYV.qrScannerShownTYV) {
            QRScannerTYVView {
                actionsTYV.qrScannerShownTYV = false
            }
            .environmentObject(modelTYV)
        }
        .sheet(isPresented: $actionsTYV.qrHistoryShownTYV) {
            QRHistoryTYVView()
                .environmentObject(modelTYV)
        }
        .sheet(isPresented: $actionsTYV.cloudShownTYV) {
            CloudTYVView()
                .environmentObject(modelTYV)
                .environmentObject(subscriptionTYV)
                .environmentObject(actionsTYV)
        }
        .sheet(isPresented: $actionsTYV.photoPickerShownTYV) {
            PhotoLibraryPickerTYV(maxSelectionTYV: 20) { imagesTYV in
                actionsTYV.photoPickerShownTYV = false
                Task { await modelTYV.createDocumentFromImagesTYV(imagesTYV, fromGalleryTYV: true) }
            } onCancelTYV: { actionsTYV.photoPickerShownTYV = false }
        }
        .sheet(isPresented: $actionsTYV.filePickerShownTYV) {
            DocumentFilePickerTYV { urlsTYV in
                actionsTYV.filePickerShownTYV = false
                Task { await modelTYV.importImageFilesTYV(urlsTYV: urlsTYV) }
            } onCancelTYV: { actionsTYV.filePickerShownTYV = false }
        }
        .sheet(isPresented: $actionsTYV.homeMoveSheetShownTYV) {
            MoveTYVSheet(targetIDsTYV: Array(modelTYV.selectedIDsTYV)) { targetTYV in
                Task {
                    await modelTYV.moveDocumentsTYV(Array(modelTYV.selectedIDsTYV), toTYV: targetTYV)
                    modelTYV.selectedIDsTYV = []
                    modelTYV.isSelectingTYV = false
                }
            }
            .environmentObject(modelTYV)
        }
        .alert("提示", isPresented: errorBindingTYV) {
            Button("好", role: .cancel) { modelTYV.errorMessageTYV = nil }
        } message: {
            Text(modelTYV.errorMessageTYV ?? "")
        }
    }

    private var editorBindingTYV: Binding<Bool> {
        Binding(
            get: { actionsTYV.editorDocumentTYV != nil },
            set: { if !$0 { actionsTYV.editorDocumentTYV = nil } }
        )
    }

    private var errorBindingTYV: Binding<Bool> {
        Binding(
            get: { modelTYV.errorMessageTYV != nil },
            set: { if !$0 { modelTYV.errorMessageTYV = nil } }
        )
    }
}

struct TYVTabBarView: View {
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @EnvironmentObject private var modelTYV: AppTYVModel

    var body: some View {
        HStack(spacing: 0) {
            tabButtonTYV(.home)
            tabButtonTYV(.tools)
            Button {
                actionsTYV.importSheetShownTYV = true
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.tyvPrimary)
                        .frame(width: 54, height: 54)
                        .shadow(color: Color.tyvPrimary.opacity(0.35), radius: 8, y: 3)
                    Image(systemName: "plus")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .contentShape(Circle())
                .padding(.horizontal, 14)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("全部工具与导入")
            .accessibilityIdentifier("tyv.add.button")
            tabButtonTYV(.settings)
        }
        .frame(height: 62)
        .padding(.horizontal, 4)
        .background(Color.tyvMainBackground)
        .overlay(alignment: .top) {
            Rectangle().fill(Color.tyvSeparator).frame(height: 0.5)
        }
    }

    private func tabButtonTYV(_ tabTYV: MainTYVTab) -> some View {
        Button {
            actionsTYV.tabTYV = tabTYV
            if tabTYV == .home {
                modelTYV.isSearchingTYV = false
                modelTYV.tagFilterTYV = nil
                modelTYV.isSelectingTYV = false
                modelTYV.selectedIDsTYV = []
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: tabTYV.iconTYV)
                    .font(.system(size: 21, weight: actionsTYV.tabTYV == tabTYV ? .semibold : .regular))
                Text(tabTYV.titleTYV).font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(actionsTYV.tabTYV == tabTYV ? Color.tyvPrimary : Color.tyvBarText)
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("tyv.tab.\(tabTYV.rawValue)")
    }
}

// MARK: - 首页底部快捷操作（与 TabBar 同处一个安全区 inset，避免互相遮挡）

struct HomeQuickActionsTYV: View {
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions

    var body: some View {
        HStack(spacing: 0) {
            actionTYV("photo.on.rectangle", "相册", "home.action.album") {
                actionsTYV.photoPickerShownTYV = true
            }
            actionTYV("folder", "文件", "home.action.file") {
                actionsTYV.filePickerShownTYV = true
            }
            actionTYV("camera.viewfinder", "扫描", "home.action.scan") {
                actionsTYV.openScannerTYV(mode: .single)
            }
            actionTYV("qrcode.viewfinder", "二维码", "home.action.qr") {
                actionsTYV.qrScannerShownTYV = true
            }
            actionTYV("sparkles", "AI 问答", "home.action.ai") {
                actionsTYV.openAskAITYV()
            }
            actionTYV("checkmark.circle", "选择", "home.action.select") {
                modelTYV.isSelectingTYV = true
            }
        }
        .padding(.horizontal, 4)
        .padding(.top, 6)
        .padding(.bottom, 4)
        .background(Color.tyvPageBackground)
        .overlay(alignment: .top) { Rectangle().fill(Color.tyvSeparator).frame(height: 0.5) }
    }

    private func actionTYV(_ iconTYV: String, _ titleTYV: String, _ identifierTYV: String, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            VStack(spacing: 4) {
                Image(systemName: iconTYV).font(.system(size: 18)).foregroundStyle(Color.tyvTextPrimary)
                Text(titleTYV).font(.system(size: 10)).foregroundStyle(Color.tyvBarText)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifierTYV)
    }
}

struct HomeSelectionActionsTYV: View {
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @State private var deleteConfirmTYV = false
    @State private var shareItemsTYV: [Any] = []
    @State private var showShareTYV = false
    @State private var isPreparingShareTYV = false

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Button {
                    let allTYV = modelTYV.documentsTYV(parentTYV: nil)
                    let idsTYV = Set(allTYV.map(\.id))
                    modelTYV.selectedIDsTYV = modelTYV.selectedIDsTYV == idsTYV ? [] : idsTYV
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle").font(.system(size: 15))
                        Text("全选").font(.system(size: 13, weight: .medium))
                    }
                    .foregroundStyle(Color.tyvPrimary)
                }
                .buttonStyle(.plain)
                Spacer()
                Text("已选择 \(modelTYV.selectedIDsTYV.count) 项")
                    .font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                Spacer()
                Button("取消") {
                    modelTYV.isSelectingTYV = false
                    modelTYV.selectedIDsTYV = []
                }
                .font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
            }
            .padding(.horizontal, 18)
            HStack(spacing: 10) {
                selectionButtonTYV("trash", "删除") { deleteConfirmTYV = true }
                selectionButtonTYV("square.and.arrow.up", "分享") {
                    shareSelectedDocumentsTYV()
                }
                selectionButtonTYV("folder", "移动") {
                    actionsTYV.homeMoveSheetShownTYV = true
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 6)
        }
        .padding(.top, 10)
        .background(Color.tyvPageBackground)
        .alert("删除文档", isPresented: $deleteConfirmTYV) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                let idsTYV = Array(modelTYV.selectedIDsTYV)
                Task {
                    await modelTYV.deleteDocumentsTYV(idsTYV)
                    modelTYV.isSelectingTYV = false
                }
            }
        } message: {
            Text("删除后无法恢复，确定要删除所选文档吗？")
        }
        .sheet(isPresented: $showShareTYV) { ShareSheetTYV(itemsTYV: shareItemsTYV) }
        .overlay {
            if isPreparingShareTYV {
                TYVBusyOverlay(titleTYV: "正在生成分享文件...", subtitleTYV: "即将完成")
            }
        }
    }

    /// 多选分享：把选中文档集合一次性生成为 PDF 并交给系统分享链路。
    private func shareSelectedDocumentsTYV() {
        guard !isPreparingShareTYV else { return }
        let documentsTYV = modelTYV.snapshotTYV.storedTYVRecords.filter { modelTYV.selectedIDsTYV.contains($0.id) && !$0.isFolder }
        guard !documentsTYV.isEmpty else { return }
        isPreparingShareTYV = true
        Task {
            let urlsTYV = await Task.detached(priority: .userInitiated) { () -> [URL] in
                documentsTYV.compactMap { documentTYV in
                    ShareTYVView.buildPDFFileTYV(
                        pagesTYV: documentTYV.pages,
                        optionsTYV: PDFTYVOptions(paperNameTYV: PreferencesTYV.paperNameTYV, includePageNumbersTYV: false),
                        nameTYV: documentTYV.name
                    )
                }
            }.value
            isPreparingShareTYV = false
            if urlsTYV.isEmpty {
                modelTYV.errorMessageTYV = "导出失败，请稍后重试"
            } else {
                shareItemsTYV = urlsTYV
                showShareTYV = true
            }
        }
    }

    private func selectionButtonTYV(_ iconTYV: String, _ titleTYV: String, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            HStack(spacing: 6) {
                Image(systemName: iconTYV).font(.system(size: 15))
                Text(titleTYV).font(.system(size: 13, weight: .medium))
            }
            .foregroundStyle(Color.tyvTextPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 40)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color.tyvCellBackground))
        }
        .buttonStyle(.plain)
    }
}
