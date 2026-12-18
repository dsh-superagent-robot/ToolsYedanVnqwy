// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI

struct PagingTYVView: View {
    let documentIDTYV: UUID
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @State private var positionTYV = PagePositionTYV.bottomCenter.rawValue
    @State private var pageModeTYV = PageModeTYV.singlePage.rawValue
    @State private var marginsTYV = MarginsTYV.default
    @State private var startPageTextTYV = "1"
    @State private var errorTextTYV: String?
    @State private var showMarginsTYV = false
    @State private var optionKindTYV: OptionKindTYV?

    enum OptionKindTYV: String, Identifiable {
        case position, mode
        var id: String { rawValue }
        var titleTYV: String { self == .position ? "Position" : "Page Mode" }
    }

    private var documentTYV: RecordTYVDocument? { modelTYV.documentTYV(idTYV: documentIDTYV) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    Text("分页排版").font(.system(size: 24, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    rowTYV("页码位置", PagePositionTYV(rawValue: positionTYV)?.titleTYV ?? "中下") {
                        optionKindTYV = .position
                    }
                    rowTYV("页面模式", PageModeTYV(rawValue: pageModeTYV)?.titleTYV ?? "单页") {
                        optionKindTYV = .mode
                    }
                    rowTYV("Margins", marginsTYV.summaryTYV) { showMarginsTYV = true }
                    HStack {
                        Text("起始页码").font(.system(size: 14, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                        Spacer()
                        TextField("1", text: $startPageTextTYV)
                            .keyboardType(.numbersAndPunctuation)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                            .padding(8)
                            .background(RoundedRectangle(cornerRadius: 5).stroke(Color.tyvBorder, lineWidth: 1))
                            .onChange(of: startPageTextTYV) { newValueTYV in
                                if Int(newValueTYV) == nil && !newValueTYV.isEmpty {
                                    errorTextTYV = "请输入有效的起始页码"
                                } else {
                                    errorTextTYV = nil
                                }
                            }
                    }
                    .padding(14).tyvCard(strokeTYV: false, cornerTYV: 10)
                    if let errorTextTYV {
                        HStack {
                            Text(errorTextTYV).font(.system(size: 12)).foregroundStyle(Color.tyvError)
                            Spacer()
                        }
                        .padding(10)
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(Color.tyvErrorBorder, lineWidth: 1))
                    }
                    Button("应用") { applyTYV() }
                        .buttonStyle(TYVPrimaryButtonStyle())
                        .padding(.top, 6)
                    if !subscriptionTYV.isPremiumTYV {
                        Text("水印与页码排版属于高级功能，部分选项需要订阅后使用。")
                            .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(16)
            }
            .background(Color.tyvMainBackground.ignoresSafeArea())
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("返回") { onCloseTYV() } }
            }
        }
        .onAppear {
            if let documentTYV {
                positionTYV = documentTYV.pagingPositionTYV
                pageModeTYV = documentTYV.pagingModeTYV
                marginsTYV = documentTYV.pagingMarginsTYV
                startPageTextTYV = "\(documentTYV.startPageNumberTYV)"
            }
        }
        .sheet(isPresented: $showMarginsTYV) {
            MarginsTYVView(marginsTYV: marginsTYV) { newMarginsTYV in
                marginsTYV = newMarginsTYV
                showMarginsTYV = false
            }
        }
        .sheet(item: $optionKindTYV) { kindTYV in
            OptionListTYVView(kindTYV: kindTYV, positionTYV: $positionTYV, pageModeTYV: $pageModeTYV)
        }
    }

    private func rowTYV(_ titleTYV: String, _ valueTYV: String, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            HStack {
                Text(titleTYV).font(.system(size: 14, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                Spacer()
                Text(valueTYV).font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
                Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(Color.tyvArrow)
            }
            .padding(14).tyvCard(strokeTYV: false, cornerTYV: 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func applyTYV() {
        guard let documentTYV else { onCloseTYV(); return }
        let startPageTYV = Int(startPageTextTYV) ?? 0
        if startPageTextTYV.isEmpty || Int(startPageTextTYV) == nil {
            errorTextTYV = "请输入有效的起始页码"
        }
        var updatedTYV = documentTYV
        updatedTYV.pagingPositionTYV = positionTYV
        updatedTYV.pagingModeTYV = pageModeTYV
        updatedTYV.pagingMarginsTYV = marginsTYV
        updatedTYV.startPageNumberTYV = startPageTYV
        Task {
            if await modelTYV.updateDocumentTYV(updatedTYV) {
                modelTYV.showToastTYV("分页排版已应用")
                onCloseTYV()
            }
        }
    }
}

struct MarginsTYVView: View {
    let marginsTYV: MarginsTYV
    let onDoneTYV: (MarginsTYV) -> Void
    @Environment(\.dismiss) private var dismissTYV
    @State private var topTYV = ""
    @State private var rightTYV = ""
    @State private var bottomTYV = ""
    @State private var leftTYV = ""

    var body: some View {
        NavigationStack {
            Form {
                ForEach([("Margin Top", $topTYV), ("Margin Right", $rightTYV), ("Margin Bottom", $bottomTYV), ("Margin Left", $leftTYV)], id: \.0) { itemTYV in
                    HStack {
                        Text(itemTYV.0).font(.system(size: 14))
                        TextField("0", text: itemTYV.1).keyboardType(.numberPad).multilineTextAlignment(.trailing)
                        Text("mm").font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                    }
                }
            }
            .navigationTitle("页边距")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        // 解析失败回落为 0，与需求的边距解析规则一致。
                        onDoneTYV(MarginsTYV(
                            topTYV: Int(topTYV) ?? 0,
                            rightTYV: Int(rightTYV) ?? 0,
                            bottomTYV: Int(bottomTYV) ?? 0,
                            leftTYV: Int(leftTYV) ?? 0
                        ))
                    }
                }
            }
        }
        .presentationDetents([.medium])
        .onAppear {
            topTYV = "\(marginsTYV.topTYV)"
            rightTYV = "\(marginsTYV.rightTYV)"
            bottomTYV = "\(marginsTYV.bottomTYV)"
            leftTYV = "\(marginsTYV.leftTYV)"
        }
    }
}

struct OptionListTYVView: View {
    let kindTYV: PagingTYVView.OptionKindTYV
    @Binding var positionTYV: Int
    @Binding var pageModeTYV: Int
    @Environment(\.dismiss) private var dismissTYV

    var body: some View {
        NavigationStack {
            List {
                if kindTYV == .position {
                    ForEach(PagePositionTYV.allCases, id: \.rawValue) { optionTYV in
                        optionRowTYV(optionTYV.titleTYV, selectedTYV: positionTYV == optionTYV.rawValue) {
                            positionTYV = optionTYV.rawValue
                            dismissTYV()
                        }
                    }
                } else {
                    ForEach(PageModeTYV.allCases, id: \.rawValue) { optionTYV in
                        optionRowTYV(optionTYV.titleTYV, selectedTYV: pageModeTYV == optionTYV.rawValue) {
                            pageModeTYV = optionTYV.rawValue
                            dismissTYV()
                        }
                    }
                }
            }
            .navigationTitle(kindTYV.titleTYV)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismissTYV() } } }
        }
        .presentationDetents([.height(kindTYV == .position ? 380 : 220)])
    }

    private func optionRowTYV(_ titleTYV: String, selectedTYV: Bool, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            HStack {
                Text(titleTYV).foregroundStyle(Color.tyvTextPrimary)
                Spacer()
                if selectedTYV { Image(systemName: "checkmark").foregroundStyle(Color.tyvPrimary) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct ReorderTYVView: View {
    let documentIDTYV: UUID
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @State private var pagesTYV: [RecordTYVPage] = []
    @State private var selectedIDsTYV: Set<UUID> = []
    @State private var showDeleteConfirmTYV = false
    @State private var showAddPickerTYV = false
    @State private var editModeTYV = EditMode.active

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "hand.point.up.left")
                    Text("长按页面并拖动可调整顺序")
                        .font(.system(size: 12))
                }
                .foregroundStyle(Color.tyvTextSecondary)
                .frame(maxWidth: .infinity)
                .padding(10)
                .background(Color.tyvCellBackground)
                List(selection: $selectedIDsTYV) {
                    ForEach(Array(pagesTYV.enumerated()), id: \.element.id) { indexTYV, pageTYV in
                        HStack(spacing: 12) {
                            PageThumbnailTYV(pageTYV: pageTYV)
                                .frame(width: 48, height: 62)
                                .clipShape(RoundedRectangle(cornerRadius: 5))
                            VStack(alignment: .leading, spacing: 4) {
                                Text("第 \(indexTYV + 1) 页").font(.system(size: 14, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                                Text("\(Int(pageTYV.createdAt.timeIntervalSince1970))")
                                    .font(.system(size: 10)).foregroundStyle(Color.tyvTextSecondary)
                            }
                            Spacer()
                            Text("\(indexTYV + 1)").font(.system(size: 11)).foregroundStyle(Color.tyvArrow)
                        }
                        .tag(pageTYV.id)
                    }
                    .onMove { sourceTYV, destinationTYV in
                        pagesTYV.move(fromOffsets: sourceTYV, toOffset: destinationTYV)
                    }
                }
                .environment(\.editMode, $editModeTYV)
                .listStyle(.plain)
                HStack(spacing: 20) {
                    Button { showDeleteConfirmTYV = true } label: {
                        Label("删除", systemImage: "trash")
                    }
                    .disabled(selectedIDsTYV.isEmpty)
                    Button { rotateSelectedTYV() } label: {
                        Label("旋转", systemImage: "rotate.right")
                    }
                    .disabled(selectedIDsTYV.isEmpty)
                    Button { showAddPickerTYV = true } label: {
                        Label("加页", systemImage: "plus.rectangle.on.rectangle")
                    }
                    Spacer()
                }
                .font(.system(size: 13))
                .foregroundStyle(Color.tyvTextPrimary)
                .padding(.horizontal, 16).padding(.vertical, 12)
                .background(Color.tyvPageBackground)
            }
            .navigationTitle("重排")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { onCloseTYV() } }
                ToolbarItem(placement: .topBarTrailing) { Button("完成") { saveOrderTYV() } }
            }
        }
        .onAppear {
            pagesTYV = modelTYV.documentTYV(idTYV: documentIDTYV)?.pages ?? []
        }
        .sheet(isPresented: $showAddPickerTYV) {
            PhotoLibraryPickerTYV(maxSelectionTYV: 10) { imagesTYV in
                showAddPickerTYV = false
                appendPagesTYV(imagesTYV)
            } onCancelTYV: { showAddPickerTYV = false }
        }
        .alert("确定要删除所选项目吗？", isPresented: $showDeleteConfirmTYV) {
            Button("取消", role: .cancel) {}
            Button("删除", role: .destructive) {
                pagesTYV.removeAll { selectedIDsTYV.contains($0.id) }
                selectedIDsTYV = []
            }
        } message: {
            Text("删除后无法恢复")
        }
    }

    private func rotateSelectedTYV() {
        for indexTYV in pagesTYV.indices where selectedIDsTYV.contains(pagesTYV[indexTYV].id) {
            pagesTYV[indexTYV].rotation = (pagesTYV[indexTYV].rotation + 90) % 360
        }
    }

    private func appendPagesTYV(_ imagesTYV: [UIImage]) {
        guard !imagesTYV.isEmpty else { return }
        Task {
            for imageTYV in imagesTYV {
                if let fileNameTYV = await modelTYV.savePageImageTYV(imageTYV) {
                    pagesTYV.append(RecordTYVPage(imageFileName: fileNameTYV, originalFileName: fileNameTYV, cropPoints: RecordTYVPoint.unitSquare))
                }
            }
        }
    }

    private func saveOrderTYV() {
        guard let documentTYV = modelTYV.documentTYV(idTYV: documentIDTYV) else { onCloseTYV(); return }
        let orderedTYV = pagesTYV
        Task {
            _ = await modelTYV.updatePagesTYV(documentIDTYV: documentTYV.id, pagesTYV: orderedTYV)
            onCloseTYV()
        }
    }
}
