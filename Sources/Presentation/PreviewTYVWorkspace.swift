// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import UIKit
import PDFKit

struct PreviewTYVWorkspace: View {
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions

    @State private var sortSheetTYV = false
    @State private var tagSheetTYV = false
    @State private var newFolderShownTYV = false
    @State private var newFolderNameTYV = ""
    @State private var newTagShownTYV = false
    @State private var newTagNameTYV = ""
    @State private var renameTargetTYV: RecordTYVDocument?
    @State private var renameNameTYV = ""
    @State private var deleteTargetsTYV: [RecordTYVDocument] = []
    @State private var deleteConfirmTYV = false
    @State private var previewDocumentTYV: RecordTYVDocument?
    @State private var shareDocumentTYV: RecordTYVDocument?
    @State private var folderPathTYV: [UUID] = []
    @State private var tagDeleteCandidateTYV: String?
    @State private var tagDeleteConfirmTYV = false
    @State private var screenshotNoticeTYV = false
    @State private var menuDocumentTYV: RecordTYVDocument?
    @State private var splitDocumentTYV: RecordTYVDocument?
    @State private var mergeDocumentTYV: RecordTYVDocument?
    @State private var compressDocumentTYV: RecordTYVDocument?

    var body: some View {
        NavigationStack(path: $folderPathTYV) {
            VStack(spacing: 0) {
                if modelTYV.isSearchingTYV {
                    searchHeaderTYV
                } else {
                    headerTYV
                }
                ScrollView {
                    VStack(spacing: 12) {
                        if !modelTYV.isSearchingTYV {
                            premiumBannerTYV
                            backupBarTYV
                            tagStripTYV
                        }
                        documentsAreaTYV
                    }
                    .padding(.horizontal, 14)
                    .padding(.top, 10)
                    .padding(.bottom, 16)
                }
                .background(Color.tyvMainBackground)
            }
            .background(Color.tyvMainBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { folderIDTYV in
                FolderTYVView(folderIDTYV: folderIDTYV, pathTYV: $folderPathTYV)
                    .environmentObject(modelTYV)
                    .environmentObject(subscriptionTYV)
                    .environmentObject(actionsTYV)
            }
        }
        .onChange(of: folderPathTYV) { newValueTYV in
            actionsTYV.hidesTabBarTYV = !newValueTYV.isEmpty
        }
        .onDisappear { actionsTYV.hidesTabBarTYV = false }
        .sheet(isPresented: $sortSheetTYV) { sortSheetViewTYV }
        .sheet(isPresented: $tagSheetTYV) { tagSheetViewTYV }
        .sheet(item: $previewDocumentTYV) { documentTYV in
            DocumentPreviewTYV(documentTYV: documentTYV)
        }
        .sheet(item: $shareDocumentTYV) { documentTYV in
            ShareTYVView(documentTYV: documentTYV, onCloseTYV: { shareDocumentTYV = nil })
                .environmentObject(modelTYV)
                .environmentObject(subscriptionTYV)
                .environmentObject(actionsTYV)
        }
        .alert("新建文件夹", isPresented: $newFolderShownTYV) {
            TextField("请输入文件夹名称", text: $newFolderNameTYV)
            Button("取消", role: .cancel) { newFolderNameTYV = "" }
            Button("创建") {
                Task { await modelTYV.createFolderTYV(nameTYV: newFolderNameTYV, parentTYV: folderPathTYV.last) }
                newFolderNameTYV = ""
            }
        } message: {
            Text("新建一个文件夹用于整理文档")
        }
        .alert("重命名", isPresented: Binding(
            get: { renameTargetTYV != nil },
            set: { if !$0 { renameTargetTYV = nil } }
        )) {
            TextField("请输入名称", text: $renameNameTYV)
            Button("取消", role: .cancel) { renameTargetTYV = nil }
            Button("保存") {
                if let targetTYV = renameTargetTYV {
                    Task { await modelTYV.renameDocumentTYV(targetTYV, toTYV: renameNameTYV) }
                }
                renameTargetTYV = nil
            }
        }
        .alert("删除文档", isPresented: $deleteConfirmTYV) {
            Button("取消", role: .cancel) { deleteTargetsTYV = [] }
            Button("删除", role: .destructive) {
                let idsTYV = deleteTargetsTYV.map(\.id)
                deleteTargetsTYV = []
                Task { await modelTYV.deleteDocumentsTYV(idsTYV) }
            }
        } message: {
            Text("删除后无法恢复，确定要删除吗？")
        }
        .confirmationDialog(menuDocumentTYV?.name ?? "文档操作", isPresented: Binding(
            get: { menuDocumentTYV != nil },
            set: { if !$0 { menuDocumentTYV = nil } }
        ), titleVisibility: .visible) {
            if let documentTYV = menuDocumentTYV {
                Button("重命名") {
                    renameTargetTYV = documentTYV
                    renameNameTYV = documentTYV.name
                    menuDocumentTYV = nil
                }
                Button("分享") {
                    shareDocumentTYV = documentTYV
                    menuDocumentTYV = nil
                }
                Button(documentTYV.isLocked ? "解锁" : "锁定") {
                    Task { await modelTYV.toggleLockTYV(documentTYV) }
                    menuDocumentTYV = nil
                }
                Button("拆分") {
                    splitDocumentTYV = documentTYV
                    menuDocumentTYV = nil
                }
                Button("合并") {
                    mergeDocumentTYV = documentTYV
                    menuDocumentTYV = nil
                }
                Button("压缩") {
                    compressDocumentTYV = documentTYV
                    menuDocumentTYV = nil
                }
                Button("删除", role: .destructive) {
                    deleteTargetsTYV = [documentTYV]
                    deleteConfirmTYV = true
                    menuDocumentTYV = nil
                }
            }
            Button("取消", role: .cancel) { menuDocumentTYV = nil }
        }
        .sheet(item: $splitDocumentTYV) { documentTYV in
            SplitTYVView(documentTYV: documentTYV, onCloseTYV: { splitDocumentTYV = nil })
        }
        .sheet(item: $mergeDocumentTYV) { documentTYV in
            MergeTYVView(sourceDocumentTYV: documentTYV, onCloseTYV: { mergeDocumentTYV = nil })
                .environmentObject(modelTYV)
        }
        .sheet(item: $compressDocumentTYV) { documentTYV in
            CompressTYVView(documentTYV: documentTYV, onCloseTYV: { compressDocumentTYV = nil })
                .environmentObject(modelTYV)
        }
        .overlay {
            if screenshotNoticeTYV {
                ScreenshotNoticeTYV { screenshotNoticeTYV = false }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.userDidTakeScreenshotNotification)) { _ in
            screenshotNoticeTYV = true
        }
    }

    // MARK: - 顶部区域

    private var headerTYV: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("PDF扫描").font(.system(size: 26, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
                    Text(modelTYV.snapshotTYV.storedTYVRecords.filter { !$0.isFolder }.count.description + " 个文档")
                        .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                }
                Spacer()
                headerIconTYV("magnifyingglass") { startSearchTYV() }
                headerIconTYV("arrow.up.arrow.down") { sortSheetTYV = true }
                headerIconTYV("folder.badge.plus") { newFolderShownTYV = true }
                headerIconTYV("crown.fill") { actionsTYV.openPaywallTYV(sourceTYV: "upgrade button") }
                headerIconTYV("icloud") { actionsTYV.cloudShownTYV = true }
            }
            .padding(.horizontal, 16)
            .padding(.top, 6)
        }
        .padding(.bottom, 8)
        .background(Color.tyvMainBackground)
    }

    private func headerIconTYV(_ iconTYV: String, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            Image(systemName: iconTYV)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Color.tyvTextPrimary)
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var searchHeaderTYV: some View {
        HStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.tyvArrow)
                TextField("搜索文档名称、标签或内容", text: $modelTYV.searchTextTYV)
                    .font(.system(size: 14))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !modelTYV.searchTextTYV.isEmpty {
                    Button {
                        modelTYV.searchTextTYV = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(Color.tyvArrow)
                    }
                }
            }
            .padding(.horizontal, 10)
            .frame(height: 38)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color.tyvCellBackground))
            Button("取消") { endSearchTYV() }
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.tyvPrimary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.tyvMainBackground)
    }

    private func startSearchTYV() {
        modelTYV.isSearchingTYV = true
        modelTYV.isSelectingTYV = false
        modelTYV.selectedIDsTYV = []
        PreferencesTYV.searchCountTYV += 1
    }

    private func endSearchTYV() {
        modelTYV.isSearchingTYV = false
        modelTYV.searchTextTYV = ""
    }

    // MARK: - 横幅 / 备份栏 / 标签

    private var premiumBannerTYV: some View {
        if subscriptionTYV.isPremiumTYV || PreferencesTYV.premiumBannerDismissedTYV {
            return AnyView(EmptyView())
        }
        return AnyView(
            Button {
                actionsTYV.openPaywallTYV(sourceTYV: "upgrade button")
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.tyvPrimary)
                        .frame(width: 42, height: 42)
                        .background(Circle().fill(Color.tyvPrimary.opacity(0.1)))
                    VStack(alignment: .leading, spacing: 3) {
                        Text("升级高级版").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                        Text("无限扫描 · 去除水印 · OCR 识别").font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                    }
                    Spacer()
                    Text("查看")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.tyvPrimary))
                    Button {
                        PreferencesTYV.premiumBannerDismissedTYV = true
                        modelTYV.lastPayloadRefreshTYV += 1
                    } label: {
                        Image(systemName: "xmark").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.tyvArrow)
                    }
                    .buttonStyle(.plain)
                }
                .padding(12)
                .tyvCard(strokeTYV: false)
            }
            .buttonStyle(.plain)
        )
    }

    private var backupBarTYV: some View {
        HStack(spacing: 10) {
            Image(systemName: "icloud.and.arrow.up")
                .font(.system(size: 16))
                .foregroundStyle(Color.tyvPrimary)
            Text("剩余 \(PreferencesTYV.freeScansLeftTYV) 次免费扫描")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.tyvTextSecondary)
            Spacer()
            Button("免费试用") {
                PreferencesTYV.markOnboardingSkippedTYV()
                actionsTYV.openPaywallTYV(sourceTYV: "limit")
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Color.tyvPrimary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.tyvCellBackground))
    }

    private var tagStripTYV: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                tagChipTYV("全部", selectedTYV: modelTYV.tagFilterTYV == nil) {
                    modelTYV.tagFilterTYV = nil
                }
                ForEach(modelTYV.snapshotTYV.allTagsTYV(), id: \.self) { tagTYV in
                    tagChipTYV(tagTYV, selectedTYV: modelTYV.tagFilterTYV == tagTYV) {
                        modelTYV.tagFilterTYV = modelTYV.tagFilterTYV == tagTYV ? nil : tagTYV
                    }
                }
                Button { tagSheetTYV = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.tyvPrimary)
                        .frame(width: 26, height: 24)
                        .background(Capsule().fill(Color.tyvPrimary.opacity(0.1)))
                }
                .buttonStyle(.plain)
            }
            .padding(.vertical, 2)
        }
    }

    private func tagChipTYV(_ titleTYV: String, selectedTYV: Bool, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            Text(titleTYV)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(selectedTYV ? Color.tyvPrimary : Color.tyvTextSecondary)
                .padding(.horizontal, 11)
                .padding(.vertical, 6)
                .background(Capsule().fill(selectedTYV ? Color.tyvTagBackground : Color.tyvCellBackground))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    // MARK: - 文档区

    private var documentsAreaTYV: some View {
        let itemsTYV = modelTYV.documentsTYV(parentTYV: folderPathTYV.last)
        return Group {
            if itemsTYV.isEmpty {
                TYVEmptyView(iconTYV: modelTYV.isSearchingTYV ? "doc.text.magnifyingglass" : "doc.on.doc",
                             titleTYV: modelTYV.isSearchingTYV ? "没有找到文档" : "还没有文档",
                             subtitleTYV: modelTYV.isSearchingTYV ? "试试其他关键词，或按名称、标签搜索" : "点击底部相机扫描，或从相册、文件导入")
            } else {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 14) {
                    ForEach(itemsTYV) { documentTYV in
                        DocumentCardTYV(documentTYV: documentTYV, isSelectingTYV: modelTYV.isSelectingTYV,
                                        isSelectedTYV: modelTYV.selectedIDsTYV.contains(documentTYV.id),
                                        onTapTYV: {
                            if modelTYV.isSelectingTYV {
                                toggleSelectionTYV(documentTYV.id)
                            } else if documentTYV.isFolder {
                                folderPathTYV.append(documentTYV.id)
                            } else {
                                previewDocumentTYV = documentTYV
                            }
                        },
                                        onMoreTYV: { moreActionsTYV(documentTYV) },
                                        onShareTYV: { shareDocumentTYV = documentTYV },
                                        onDeleteTYV: {
                                            deleteTargetsTYV = [documentTYV]
                                            deleteConfirmTYV = true
                                        })
                    }
                }
            }
        }
    }

    private func toggleSelectionTYV(_ idTYV: UUID) {
        if modelTYV.selectedIDsTYV.contains(idTYV) {
            modelTYV.selectedIDsTYV.remove(idTYV)
        } else {
            modelTYV.selectedIDsTYV.insert(idTYV)
        }
        if modelTYV.selectedIDsTYV.isEmpty { modelTYV.isSelectingTYV = false }
    }

    private func moreActionsTYV(_ documentTYV: RecordTYVDocument) {
        if modelTYV.isSelectingTYV {
            toggleSelectionTYV(documentTYV.id)
            return
        }
        menuDocumentTYV = documentTYV
    }

    // MARK: - 底部操作条

    // MARK: - 排序 / 标签

    private var sortSheetViewTYV: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("排序方式").font(.system(size: 18, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
            VStack(alignment: .leading, spacing: 2) {
                ForEach(RecordTYVSortOption.allCases, id: \.rawValue) { optionTYV in
                    Button {
                        modelTYV.sortOptionTYV = optionTYV
                        PreferencesTYV.sortOptionRawTYV = optionTYV.rawValue
                        sortSheetTYV = false
                    } label: {
                        HStack {
                            Text(optionTYV.titleTYV)
                                .font(.system(size: 15))
                                .foregroundStyle(modelTYV.sortOptionTYV == optionTYV ? Color.tyvPrimary : Color.tyvTextPrimary)
                            Spacer()
                            if modelTYV.sortOptionTYV == optionTYV {
                                Image(systemName: "checkmark").foregroundStyle(Color.tyvPrimary)
                            }
                        }
                        .padding(.vertical, 13)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Divider().background(Color.tyvSeparator)
                }
            }
            Text("当前排序：\(modelTYV.sortOptionTYV.summaryTYV)")
                .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
        }
        .padding(20)
        .presentationDetents([.height(340)])
        .presentationDragIndicator(.visible)
    }

    private var tagSheetViewTYV: some View {
        NavigationStack {
            List {
                Section("全部标签") {
                    ForEach(modelTYV.snapshotTYV.allTagsTYV(), id: \.self) { tagTYV in
                        HStack {
                            Button {
                                modelTYV.tagFilterTYV = tagTYV
                                tagSheetTYV = false
                            } label: {
                                HStack {
                                    Image(systemName: modelTYV.tagFilterTYV == tagTYV ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(Color.tyvPrimary)
                                    Text(tagTYV).foregroundStyle(Color.tyvTextPrimary)
                                    Spacer()
                                    Text("\(modelTYV.snapshotTYV.storedTYVRecords.filter { $0.tags.contains(tagTYV) }.count)")
                                        .font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .swipeActions {
                            Button("删除", role: .destructive) {
                                tagDeleteCandidateTYV = tagTYV
                                tagDeleteConfirmTYV = true
                            }
                        }
                    }
                }
                Section {
                    HStack {
                        TextField("新建标签名称", text: $newTagNameTYV)
                        Button("添加") {
                            Task { await modelTYV.addTagTYV(newTagNameTYV) }
                            newTagNameTYV = ""
                        }
                        .foregroundStyle(Color.tyvPrimary)
                    }
                } header: {
                    Text("新建标签")
                }
            }
            .navigationTitle("标签")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") { tagSheetTYV = false }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { tagSheetTYV = false }
                }
            }
            .alert("删除标签", isPresented: $tagDeleteConfirmTYV) {
                Button("取消", role: .cancel) { tagDeleteCandidateTYV = nil }
                Button("删除", role: .destructive) {
                    if let tagDeleteCandidateTYV {
                        Task { await modelTYV.deleteTagTYV(tagDeleteCandidateTYV) }
                    }
                    tagDeleteCandidateTYV = nil
                }
            } message: {
                Text("删除标签后无法恢复，确定要删除吗？")
            }
        }
        .presentationDetents([.medium, .large])
    }
}

// MARK: - 文档卡片

struct DocumentCardTYV: View {
    let documentTYV: RecordTYVDocument
    let isSelectingTYV: Bool
    let isSelectedTYV: Bool
    let onTapTYV: () -> Void
    let onMoreTYV: () -> Void
    let onShareTYV: () -> Void
    let onDeleteTYV: () -> Void

    @State private var thumbnailTYV: UIImage?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                Button(action: onTapTYV) {
                    VStack {
                        if let thumbnailTYV {
                            Image(uiImage: thumbnailTYV)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(height: 150)
                                .clipped()
                        } else if documentTYV.isFolder {
                            folderThumbnailTYV
                        } else {
                            folderThumbnailTYV
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 150)
                    .background(Color.tyvGridBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelectedTYV ? Color.tyvPrimary : Color.tyvBorder, lineWidth: isSelectedTYV ? 2 : 0.6)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)

                if isSelectingTYV {
                    TYVCheckbox(selectedTYV: isSelectedTYV)
                        .padding(8)
                } else {
                    HStack(spacing: 6) {
                        Button(action: onShareTYV) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(Color.tyvTextPrimary)
                                .frame(width: 26, height: 26)
                                .background(Circle().fill(Color.tyvPageBackground.opacity(0.9)))
                        }
                        .buttonStyle(.plain)
                        Button(action: onMoreTYV) {
                            Image(systemName: "ellipsis")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Color.tyvTextPrimary)
                                .frame(width: 26, height: 26)
                                .background(Circle().fill(Color.tyvPageBackground.opacity(0.9)))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(8)
                }

                if documentTYV.isLocked {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.white)
                        .padding(5)
                        .background(Circle().fill(Color.black.opacity(0.5)))
                        .padding(8)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                }
            }

            Button(action: onTapTYV) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(documentTYV.name)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.tyvTextPrimary)
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        Image(systemName: documentTYV.isFolder ? "folder.fill" : "doc.text.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(Color.tyvTextSecondary)
                        Text(documentTYV.isFolder ? "文件夹" : "\(documentTYV.pageCountTYV) 页")
                            .font(.system(size: 10))
                            .foregroundStyle(Color.tyvTextSecondary)
                        Text(documentTYV.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.system(size: 9))
                            .foregroundStyle(Color.tyvTextSecondary)
                            .lineLimit(1)
                    }
                    if !documentTYV.tags.isEmpty {
                        HStack(spacing: 4) {
                            ForEach(documentTYV.tags.prefix(2), id: \.self) { tagTYV in
                                Text(tagTYV)
                                    .font(.system(size: 8))
                                    .foregroundStyle(Color.tyvPrimary)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(Capsule().fill(Color.tyvTagBackground))
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .contextMenu {
                Button("重命名", systemImage: "pencil", action: onMoreTYV)
                Button("分享", systemImage: "square.and.arrow.up", action: onShareTYV)
                Button("删除", systemImage: "trash", role: .destructive, action: onDeleteTYV)
            }
        }
        .task(id: documentTYV.id) {
            guard !documentTYV.isFolder, let firstPage = documentTYV.pages.first else { return }
            let pageTYV = firstPage
            let resultTYV = await Task.detached(priority: .utility) { () -> UIImage? in
                guard let imageTYV = ImageTYVRenderer.imageTYV(forTYVPage: pageTYV) else { return nil }
                return ImageTYVRenderer.downsampledTYV(imageTYV, maxPixelTYV: 360)
            }.value
            thumbnailTYV = resultTYV
        }
    }

    private var folderThumbnailTYV: some View {
        ZStack {
            LinearGradient(colors: [Color.tyvPrimary.opacity(0.12), Color.tyvMainBackground],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Image(systemName: documentTYV.isFolder ? "folder" : "doc.text")
                .font(.system(size: 42, weight: .light))
                .foregroundStyle(Color.tyvPrimary.opacity(0.8))
        }
    }
}

// MARK: - 文件夹页

struct FolderTYVView: View {
    let folderIDTYV: UUID
    @Binding var pathTYV: [UUID]
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions

    @State private var previewDocumentTYV: RecordTYVDocument?
    @State private var shareDocumentTYV: RecordTYVDocument?
    @State private var deleteTargetTYV: RecordTYVDocument?
    @State private var showDeleteConfirmTYV = false
    @State private var showNewFolderTYV = false
    @State private var newFolderNameTYV = ""
    @State private var showSortTYV = false
    @State private var isSelectingTYV = false
    @State private var selectedIDsTYV: Set<UUID> = []
    @State private var moveShownTYV = false
    @State private var folderRenameTargetTYV: RecordTYVDocument?
    @State private var folderRenameNameTYV = ""

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.tyvMainBackground.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(modelTYV.folderDocumentsTYV(parentTYV: folderIDTYV)) { documentTYV in
                        HStack(spacing: 12) {
                            if isSelectingTYV {
                                TYVCheckbox(selectedTYV: selectedIDsTYV.contains(documentTYV.id))
                            }
                            Button {
                                if isSelectingTYV {
                                    if selectedIDsTYV.contains(documentTYV.id) { selectedIDsTYV.remove(documentTYV.id) } else { selectedIDsTYV.insert(documentTYV.id) }
                                } else if documentTYV.isFolder {
                                    pathTYV.append(documentTYV.id)
                                } else {
                                    previewDocumentTYV = documentTYV
                                }
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: documentTYV.isFolder ? "folder.fill" : "doc.text.fill")
                                        .font(.system(size: 24))
                                        .foregroundStyle(Color.tyvPrimary)
                                        .frame(width: 40, height: 44)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(documentTYV.name).font(.system(size: 15, weight: .semibold))
                                            .foregroundStyle(Color.tyvTextPrimary).lineLimit(1)
                                        Text((documentTYV.isFolder ? "文件夹" : "\(documentTYV.pageCountTYV) 页") + " · " + documentTYV.date.formatted(date: .abbreviated, time: .shortened))
                                            .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                                    }
                                    Spacer()
                                    if !isSelectingTYV {
                                        Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(Color.tyvArrow)
                                    }
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(12)
                        .tyvCard(strokeTYV: false)
                        .contextMenu {
                            Button("重命名") {
                                folderRenameTargetTYV = documentTYV
                                folderRenameNameTYV = documentTYV.name
                            }
                            Button("分享") { shareDocumentTYV = documentTYV }
                            Button("删除", role: .destructive) {
                                deleteTargetTYV = documentTYV
                                showDeleteConfirmTYV = true
                            }
                        }
                    }
                    if modelTYV.folderDocumentsTYV(parentTYV: folderIDTYV).isEmpty {
                        TYVEmptyView(iconTYV: "folder", titleTYV: "文件夹是空的", subtitleTYV: "返回首页导入或新建文档")
                    }
                }
                .padding(14)
                .padding(.bottom, 90)
            }
            if isSelectingTYV {
                HStack(spacing: 14) {
                    Button("全选") {
                        let idsTYV = Set(modelTYV.folderDocumentsTYV(parentTYV: folderIDTYV).map(\.id))
                        selectedIDsTYV = selectedIDsTYV == idsTYV ? [] : idsTYV
                    }
                    Button("删除") {
                        let targetsTYV = modelTYV.snapshotTYV.storedTYVRecords.filter { selectedIDsTYV.contains($0.id) }
                        if let firstTYV = targetsTYV.first {
                            deleteTargetTYV = firstTYV
                            showDeleteConfirmTYV = true
                        }
                    }
                    Button("移动") { moveShownTYV = true }
                    Spacer()
                    Text("\(selectedIDsTYV.count) Selected").font(.system(size: 12, weight: .semibold))
                    Button("取消") { isSelectingTYV = false; selectedIDsTYV = [] }
                }
                .font(.system(size: 13, weight: .medium))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.tyvPageBackground)
            }
        }
        .navigationTitle(modelTYV.documentTYV(idTYV: folderIDTYV)?.name ?? "文件夹")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .top, spacing: 0) {
            HStack(spacing: 12) {
                Button {
                    pathTYV.removeLast()
                } label: {
                    Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color.tyvTextPrimary)
                        .frame(width: 34, height: 34)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Text(modelTYV.documentTYV(idTYV: folderIDTYV)?.name ?? "文件夹")
                    .font(.system(size: 17, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary).lineLimit(1)
                Spacer()
                Button { showSortTYV = true } label: { Image(systemName: "arrow.up.arrow.down") }
                Button { showNewFolderTYV = true } label: { Image(systemName: "folder.badge.plus") }
                Button { isSelectingTYV.toggle(); selectedIDsTYV = [] } label: { Image(systemName: "checkmark.circle") }
                Button { actionsTYV.openScannerTYV(mode: .single) } label: { Image(systemName: "camera") }
            }
            .font(.system(size: 17))
            .foregroundStyle(Color.tyvTextPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color.tyvMainBackground)
        }
        .sheet(item: $previewDocumentTYV) { documentTYV in DocumentPreviewTYV(documentTYV: documentTYV) }
        .sheet(item: $shareDocumentTYV) { documentTYV in
            ShareTYVView(documentTYV: documentTYV, onCloseTYV: { shareDocumentTYV = nil })
                .environmentObject(modelTYV).environmentObject(subscriptionTYV).environmentObject(actionsTYV)
        }
        .sheet(isPresented: $moveShownTYV) {
            MoveTYVSheet(targetIDsTYV: Array(selectedIDsTYV)) { targetTYV in
                Task { await modelTYV.moveDocumentsTYV(Array(selectedIDsTYV), toTYV: targetTYV) }
            }
            .environmentObject(modelTYV)
        }
        .alert("新建文件夹", isPresented: $showNewFolderTYV) {
            TextField("请输入文件夹名称", text: $newFolderNameTYV)
            Button("取消", role: .cancel) { newFolderNameTYV = "" }
            Button("创建") {
                Task { await modelTYV.createFolderTYV(nameTYV: newFolderNameTYV, parentTYV: folderIDTYV) }
                newFolderNameTYV = ""
            }
        }
        .alert("删除文档", isPresented: $showDeleteConfirmTYV) {
            Button("取消", role: .cancel) { deleteTargetTYV = nil }
            Button("删除", role: .destructive) {
                let idsTYV = deleteTargetTYV.map { [$0.id] + Array(selectedIDsTYV) } ?? Array(selectedIDsTYV)
                Task {
                    await modelTYV.deleteDocumentsTYV(Array(Set(idsTYV)))
                    selectedIDsTYV = []
                    isSelectingTYV = false
                }
                deleteTargetTYV = nil
            }
        } message: {
            Text("删除后无法恢复，确定要删除吗？")
        }
        .alert("重命名", isPresented: Binding(
            get: { folderRenameTargetTYV != nil },
            set: { if !$0 { folderRenameTargetTYV = nil } }
        )) {
            TextField("请输入名称", text: $folderRenameNameTYV)
            Button("取消", role: .cancel) { folderRenameTargetTYV = nil }
            Button("保存") {
                if let targetTYV = folderRenameTargetTYV {
                    Task { await modelTYV.renameDocumentTYV(targetTYV, toTYV: folderRenameNameTYV) }
                }
                folderRenameTargetTYV = nil
            }
        }
        .onAppear { actionsTYV.hidesTabBarTYV = true }
        .onDisappear { actionsTYV.hidesTabBarTYV = false }
    }
}

// MARK: - 预览 / 移动 / 截图提示

struct DocumentPreviewTYV: View {
    let documentTYV: RecordTYVDocument
    @Environment(\.dismiss) private var dismissTYV
    @State private var pdfDataTYV: Data?
    @State private var isLoadingTYV = true

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let pdfDataTYV {
                PDFKitTYVView(dataTYV: pdfDataTYV)
                    .ignoresSafeArea(edges: .bottom)
            } else if isLoadingTYV {
                ProgressView("正在生成预览").tint(.white).foregroundStyle(.white)
            } else {
                TYVEmptyView(iconTYV: "doc.text", titleTYV: "无法预览", subtitleTYV: "文档页面不可用")
            }
            VStack {
                HStack {
                    Button { dismissTYV() } label: {
                        Image(systemName: "xmark").font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white).frame(width: 34, height: 34)
                            .background(Circle().fill(Color.black.opacity(0.45)))
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    Text(documentTYV.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white).lineLimit(1)
                    Spacer()
                    Menu {
                        Button("分享") {}
                        Button("关闭") { dismissTYV() }
                    } label: {
                        Image(systemName: "ellipsis").foregroundStyle(.white).frame(width: 34, height: 34)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                Spacer()
                HStack {
                    Text("\(documentTYV.pageCountTYV) 页").font(.system(size: 12)).foregroundStyle(.white.opacity(0.8))
                    Spacer()
                    Text("长按页面可快速定位").font(.system(size: 12)).foregroundStyle(.white.opacity(0.6))
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
        }
        .task {
            let pagesTYV = documentTYV.pages
            let dataTYV = await Task.detached(priority: .userInitiated) { () -> Data? in
                ImageTYVRenderer.makePDFTYV(pagesTYV: pagesTYV, optionsTYV: PDFTYVOptions(
                    paperNameTYV: PreferencesTYV.paperNameTYV,
                    includePageNumbersTYV: false
                ))
            }.value
            pdfDataTYV = dataTYV
            isLoadingTYV = false
        }
    }
}

struct PDFKitTYVView: UIViewRepresentable {
    let dataTYV: Data

    func makeUIView(context: Context) -> PDFView {
        let viewTYV = PDFView()
        viewTYV.autoScales = true
        viewTYV.displayMode = .singlePageContinuous
        viewTYV.displayDirection = .vertical
        viewTYV.backgroundColor = .black
        viewTYV.document = PDFDocument(data: dataTYV)
        return viewTYV
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document == nil { uiView.document = PDFDocument(data: dataTYV) }
    }
}

struct MoveTYVSheet: View {
    let targetIDsTYV: [UUID]
    let onMoveTYV: (UUID?) -> Void
    @EnvironmentObject private var modelTYV: AppTYVModel
    @Environment(\.dismiss) private var dismissTYV

    var body: some View {
        NavigationStack {
            List {
                Button {
                    onMoveTYV(nil)
                    dismissTYV()
                } label: {
                    Label("根目录", systemImage: "house")
                }
                ForEach(modelTYV.snapshotTYV.storedTYVRecords.filter(\.isFolder)) { folderTYV in
                    Button {
                        onMoveTYV(folderTYV.id)
                        dismissTYV()
                    } label: {
                        Label(folderTYV.name, systemImage: "folder")
                    }
                }
            }
            .navigationTitle("移动到")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("取消") { dismissTYV() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct ScreenshotNoticeTYV: View {
    let onCloseTYV: () -> Void
    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName: "camera.viewfinder").font(.system(size: 28)).foregroundStyle(Color.tyvPrimary)
                Text("已保存截图").font(.system(size: 16, weight: .semibold))
                Text("截图可能包含文档中的隐私内容，请注意分享范围。")
                    .font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                    .multilineTextAlignment(.center)
                Button("关闭") { onCloseTYV() }
                    .font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
            }
            .padding(22)
            .frame(width: 260)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color.tyvPageBackground))
        }
    }
}
