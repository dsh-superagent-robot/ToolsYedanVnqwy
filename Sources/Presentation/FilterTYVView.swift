// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI

struct FilterTYVView: View {
    let documentIDTYV: UUID
    let pageIndexTYV: Int
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions

    @State private var baseImageTYV: UIImage?
    @State private var previewImageTYV: UIImage?
    @State private var selectedFilterIDTYV = "original"
    @State private var brightnessTYV = 0.0
    @State private var contrastTYV = 0.0
    @State private var autoEnhanceTYV = false
    @State private var previousFilterIDTYV = "original"
    @State private var isApplyingTYV = false
    @State private var dismissAfterPaywallTYV = false

    private var documentTYV: RecordTYVDocument? { modelTYV.documentTYV(idTYV: documentIDTYV) }
    private var pageTYV: RecordTYVPage? {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { return nil }
        return documentTYV.pages[pageIndexTYV]
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 0) {
                headerTYV
                if let previewImageTYV {
                    Image(uiImage: previewImageTYV)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(.horizontal, 12)
                } else {
                    ProgressView().tint(.white).frame(maxHeight: .infinity)
                }
                filterStripTYV
                parameterAreaTYV
                bottomBarTYV
            }
            if isApplyingTYV {
                TYVBusyOverlay(titleTYV: "正在应用滤镜...", subtitleTYV: "即将完成")
            }
        }
        .onAppear(perform: loadTYV)
        .onChange(of: selectedFilterIDTYV) { _ in
            refreshPreviewTYV()
        }
        .onChange(of: brightnessTYV) { _ in refreshPreviewTYV() }
        .onChange(of: contrastTYV) { _ in refreshPreviewTYV() }
        .tyvPaywallCover()
    }

    private var headerTYV: some View {
        HStack {
            Button { onCloseTYV() } label: {
                Image(systemName: "xmark").foregroundStyle(.white).font(.system(size: 16, weight: .semibold))
                    .frame(width: 38, height: 38).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Spacer()
            Text("滤镜与增强").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
            Spacer()
            Button { applyTYV(allTYV: false) } label: {
                Text("保存").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
    }

    private var filterStripTYV: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(CatalogTYV.filtersTYV) { filterTYV in
                    Button {
                        if filterTYV.isPremiumTYV && !subscriptionTYV.isPremiumTYV {
                            requestFilterPremiumTYV(filterTYV)
                            return
                        }
                        if autoEnhanceTYV && filterTYV.id != "enhance" {
                            autoEnhanceTYV = false
                        }
                        selectedFilterIDTYV = filterTYV.id
                    } label: {
                        VStack(spacing: 5) {
                            ZStack(alignment: .topTrailing) {
                                if let thumbnailTYV = filteredThumbnailTYV(filterTYV.id) {
                                    Image(uiImage: thumbnailTYV)
                                        .resizable().aspectRatio(contentMode: .fill)
                                        .frame(width: 56, height: 56).clipped()
                                        .cornerRadius(6)
                                } else {
                                    RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.1)).frame(width: 56, height: 56)
                                }
                                if filterTYV.isPremiumTYV && !subscriptionTYV.isPremiumTYV {
                                    Image(systemName: "crown.fill").font(.system(size: 8))
                                        .foregroundStyle(Color.tyvPrimary)
                                        .padding(3).background(Circle().fill(Color.black.opacity(0.6)))
                                }
                            }
                            Text(filterTYV.nameTYV).font(.system(size: 10))
                                .foregroundStyle(selectedFilterIDTYV == filterTYV.id ? Color.tyvPrimary : .white.opacity(0.7))
                        }
                        .frame(width: 60)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .background(Color.black)
    }

    private var parameterAreaTYV: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Text("亮度").font(.system(size: 11)).foregroundStyle(.white.opacity(0.7)).frame(width: 40)
                Slider(value: $brightnessTYV, in: -100...100).tint(Color.tyvPrimary)
                Text("\(Int(brightnessTYV))").font(.system(size: 10)).foregroundStyle(.white.opacity(0.7)).frame(width: 34)
            }
            HStack(spacing: 10) {
                Text("对比度").font(.system(size: 11)).foregroundStyle(.white.opacity(0.7)).frame(width: 40)
                Slider(value: $contrastTYV, in: -100...100).tint(Color.tyvPrimary)
                Text("\(Int(contrastTYV))").font(.system(size: 10)).foregroundStyle(.white.opacity(0.7)).frame(width: 34)
            }
            HStack {
                Toggle(isOn: Binding(get: { autoEnhanceTYV }, set: { newValueTYV in
                    autoEnhanceTYV = newValueTYV
                    if newValueTYV {
                        previousFilterIDTYV = selectedFilterIDTYV
                        selectedFilterIDTYV = "enhance"
                    } else if selectedFilterIDTYV == "enhance" {
                        selectedFilterIDTYV = previousFilterIDTYV == "enhance" ? "original" : previousFilterIDTYV
                    }
                })) {
                    Text("自动增强").font(.system(size: 12)).foregroundStyle(.white.opacity(0.8))
                }
                .tint(Color.tyvPrimary)
                Button {
                    applyTYV(allTYV: true)
                } label: {
                    Text("应用到全部").font(.system(size: 12, weight: .medium)).foregroundStyle(Color.tyvPrimary)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .background(Capsule().fill(Color.tyvPrimary.opacity(0.15)))
                }
                .buttonStyle(.plain)
            }
            Text("使用滤镜优化扫描效果，也可以试试黑白滤镜")
                .font(.system(size: 10)).foregroundStyle(.white.opacity(0.45))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var bottomBarTYV: some View {
        HStack(spacing: 12) {
            Button { onCloseTYV() } label: {
                Text("取消").font(.system(size: 15, weight: .medium)).foregroundStyle(.white.opacity(0.75))
                    .frame(maxWidth: .infinity).frame(height: 46)
            }
            Button { applyTYV(allTYV: false) } label: {
                Text("继续").font(.system(size: 15, weight: .semibold)).foregroundStyle(.black)
                    .frame(maxWidth: .infinity).frame(height: 46)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color.tyvPrimary))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.black)
    }

    private func loadTYV() {
        guard let pageTYV else { onCloseTYV(); return }
        selectedFilterIDTYV = pageTYV.filterID
        brightnessTYV = pageTYV.brightness
        contrastTYV = pageTYV.contrast
        Task {
            let baseTYV = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                guard let sourceTYV = ImageTYVRenderer.imageTYV(forTYVPage: pageTYV) else { return nil }
                let rotatedTYV = ImageTYVRenderer.rotatedImageTYV(sourceTYV, degreesTYV: pageTYV.rotation)
                let croppedTYV = ImageTYVRenderer.croppedImageTYV(rotatedTYV, quadTYV: pageTYV.cropPoints)
                let erasedTYV = ImageTYVRenderer.applyingEraserTYV(croppedTYV, strokesTYV: pageTYV.eraseStrokes)
                return ImageTYVRenderer.downsampledTYV(erasedTYV, maxPixelTYV: 1200)
            }.value
            baseImageTYV = baseTYV
            refreshPreviewTYV()
        }
    }

    private func filteredThumbnailTYV(_ filterIDTYV: String) -> UIImage? {
        guard let baseImageTYV else { return nil }
        return ImageTYVRenderer.filteredImageTYV(ImageTYVRenderer.downsampledTYV(baseImageTYV, maxPixelTYV: 120),
                                                  filterIDTYV: filterIDTYV, brightnessTYV: 0, contrastTYV: 0)
    }

    private func refreshPreviewTYV() {
        guard let baseImageTYV else { return }
        let filterIDTYV = selectedFilterIDTYV
        let brightnessTYV = brightnessTYV
        let contrastTYV = contrastTYV
        Task {
            let filteredTYV = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                ImageTYVRenderer.filteredImageTYV(baseImageTYV, filterIDTYV: filterIDTYV, brightnessTYV: brightnessTYV, contrastTYV: contrastTYV)
            }.value
            previewImageTYV = filteredTYV
        }
    }

    private func requestFilterPremiumTYV(_ filterTYV: FilterTYVItem) {
        actionsTYV.requirePremiumTYV(sourceTYV: "filter") {
            selectedFilterIDTYV = filterTYV.id
        }
    }

    private func applyTYV(allTYV: Bool) {
        guard let documentTYV, documentTYV.pages.indices.contains(pageIndexTYV) else { onCloseTYV(); return }
        if !subscriptionTYV.isPremiumTYV {
            PreferencesTYV.filterUsedCountTYV += 1
            if PreferencesTYV.filterUsedCountTYV > 5 {
                actionsTYV.requirePremiumTYV(sourceTYV: "filter") {
                    applyTYV(allTYV: allTYV)
                }
                return
            }
        }
        isApplyingTYV = true
        var pagesTYV = documentTYV.pages
        if allTYV {
            for indexTYV in pagesTYV.indices {
                pagesTYV[indexTYV].filterID = selectedFilterIDTYV
                pagesTYV[indexTYV].brightness = brightnessTYV
                pagesTYV[indexTYV].contrast = contrastTYV
            }
        } else {
            pagesTYV[pageIndexTYV].filterID = selectedFilterIDTYV
            pagesTYV[pageIndexTYV].brightness = brightnessTYV
            pagesTYV[pageIndexTYV].contrast = contrastTYV
        }
        Task {
            _ = await modelTYV.updatePagesTYV(documentIDTYV: documentIDTYV, pagesTYV: pagesTYV)
            isApplyingTYV = false
            modelTYV.showToastTYV(allTYV ? "已应用到全部页面" : "滤镜已应用")
            onCloseTYV()
        }
    }
}
