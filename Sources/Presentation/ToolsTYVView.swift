// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI

struct ToolsTYVView: View {
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @State private var showPhotoPickerTYV = false
    @State private var showFilePickerTYV = false
    @State private var showOCRDocsTYV = false

    private let toolsTYV: [(String, String, String)] = [
        ("camera.viewfinder", "扫描文档", "自动裁边与透视校正"),
        ("camera.on.rectangle", "批量扫描", "连续拍摄多页文档"),
        ("photo.on.rectangle.angled", "相册导入", "从相册选择图片"),
        ("folder", "文件导入", "导入 PDF 或图片"),
        ("doc.badge.plus", "空白页", "新建一页空白文档"),
        ("person.text.rectangle", "证件 / 护照", "双面扫描与排版"),
        ("qrcode.viewfinder", "二维码扫描", "识别链接、短信与邮件"),
        ("clock.arrow.circlepath", "扫码历史", "查看最近的扫码记录"),
        ("text.viewfinder", "图转文字", "OCR 识别文档文字"),
        ("icloud.and.arrow.up", "云备份", "iCloud 文档备份"),
        ("crown.fill", "会员中心", "解锁全部高级功能"),
        ("gearshape", "设置", "扫描、PDF、语言与地区")
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    aiBannerTYV
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                        ForEach(Array(toolsTYV.enumerated()), id: \.offset) { _, toolTYV in
                            toolCardTYV(toolTYV.0, toolTYV.1, toolTYV.2)
                        }
                    }
                    recentDocumentsTYV
                }
                .padding(16)
            }
            .background(Color.tyvMainBackground.ignoresSafeArea())
            .navigationTitle("全部工具")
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
        .sheet(isPresented: $showOCRDocsTYV) {
            OCRDocumentPickerTYV { documentIDTYV in
                showOCRDocsTYV = false
                actionsTYV.editorStartOCRTYV = true
                actionsTYV.openEditorTYV(documentTYV: documentIDTYV)
            } onCancelTYV: { showOCRDocsTYV = false }
            .environmentObject(modelTYV)
        }
    }

    private var aiBannerTYV: some View {
        Button {
            actionsTYV.openAskAITYV()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.18)).frame(width: 54, height: 54)
                    Image(systemName: "sparkles").font(.system(size: 24)).foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("AI 文档问答").font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                    Text("总结、精简、检查逻辑，一键理解文档").font(.system(size: 11)).foregroundStyle(.white.opacity(0.85))
                }
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(.white.opacity(0.8))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(LinearGradient(colors: [Color.tyvPrimary, Color.tyvSecondary], startPoint: .topLeading, endPoint: .bottomTrailing))
            )
        }
        .buttonStyle(.plain)
    }

    private func toolCardTYV(_ iconTYV: String, _ titleTYV: String, _ subtitleTYV: String) -> some View {
        Button {
            handleToolTYV(titleTYV)
        } label: {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: iconTYV)
                    .font(.system(size: 23, weight: .light))
                    .foregroundStyle(Color.tyvPrimary)
                Text(titleTYV).font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                Text(subtitleTYV).font(.system(size: 10)).foregroundStyle(Color.tyvTextSecondary).lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .frame(height: 106)
            .tyvCard(strokeTYV: false)
            .contentShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private var recentDocumentsTYV: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("最近文档").font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
            let documentsTYV = modelTYV.snapshotTYV.storedTYVRecords
                .filter { !$0.isFolder }
                .sorted { $0.date > $1.date }
                .prefix(5)
            if documentsTYV.isEmpty {
                Text("暂无文档，先扫描或导入一份吧。").font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(Array(documentsTYV)) { documentTYV in
                            Button {
                                actionsTYV.openEditorTYV(documentTYV: documentTYV.id)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Image(systemName: "doc.text.fill").font(.system(size: 22)).foregroundStyle(Color.tyvPrimary)
                                    Text(documentTYV.name).font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(Color.tyvTextPrimary).lineLimit(1)
                                    Text("\(documentTYV.pageCountTYV) 页").font(.system(size: 9)).foregroundStyle(Color.tyvTextSecondary)
                                }
                                .padding(10)
                                .frame(width: 120, alignment: .leading)
                                .tyvCard(strokeTYV: false, cornerTYV: 10)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
        .padding(.top, 4)
    }

    private func handleToolTYV(_ titleTYV: String) {
        switch titleTYV {
        case "扫描文档", "批量扫描":
            actionsTYV.openScannerTYV(mode: titleTYV == "批量扫描" ? .multi : .single)
        case "相册导入":
            showPhotoPickerTYV = true
        case "文件导入":
            showFilePickerTYV = true
        case "空白页":
            Task {
                await modelTYV.createBlankDocumentTYV()
                if let latestTYV = modelTYV.snapshotTYV.storedTYVRecords.filter({ !$0.isFolder }).max(by: { $0.date < $1.date }) {
                    actionsTYV.openEditorTYV(documentTYV: latestTYV.id)
                }
            }
        case "证件 / 护照":
            actionsTYV.idSelectionShownTYV = true
        case "二维码扫描":
            actionsTYV.qrScannerShownTYV = true
        case "扫码历史":
            actionsTYV.qrHistoryShownTYV = true
        case "图转文字":
            actionsTYV.requirePremiumTYV(sourceTYV: "image_to_text") { showOCRDocsTYV = true }
        case "云备份":
            actionsTYV.cloudShownTYV = true
        case "会员中心":
            actionsTYV.openPaywallTYV(sourceTYV: "upgrade button")
        case "设置":
            actionsTYV.tabTYV = .settings
        default:
            break
        }
    }
}

struct OCRDocumentPickerTYV: View {
    let onPickTYV: (UUID) -> Void
    let onCancelTYV: () -> Void
    @EnvironmentObject private var modelTYV: AppTYVModel

    var body: some View {
        NavigationStack {
            List {
                let documentsTYV = modelTYV.snapshotTYV.storedTYVRecords.filter { !$0.isFolder }
                if documentsTYV.isEmpty {
                    Text("暂无可识别的文档").foregroundStyle(Color.tyvTextSecondary)
                }
                ForEach(documentsTYV) { documentTYV in
                    Button {
                        onPickTYV(documentTYV.id)
                    } label: {
                        HStack {
                            Image(systemName: "doc.text.fill").foregroundStyle(Color.tyvPrimary)
                            VStack(alignment: .leading) {
                                Text(documentTYV.name).foregroundStyle(Color.tyvTextPrimary).lineLimit(1)
                                Text("\(documentTYV.pageCountTYV) 页").font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(Color.tyvArrow)
                        }
                    }
                }
            }
            .navigationTitle("选择要识别文字的文档")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("取消") { onCancelTYV() } } }
        }
    }
}
