// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import UIKit

struct IDSelectionTYVView: View {
    let modeSelectionTYV: (ScannerTYVMode) -> Void
    let cancelTYV: () -> Void
    @State private var modeTYV: ScannerTYVMode = .idCard

    var body: some View {
        ZStack {
            Color.tyvMainBackground.ignoresSafeArea()
            VStack(spacing: 20) {
                HStack {
                    Button { cancelTYV() } label: {
                        Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(Color.tyvTextPrimary)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
                .padding(.horizontal, 16)
                Text("证件与护照扫描").font(.system(size: 22, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
                Text("选择要扫描的证件类型，正面和反面将保存到同一文档。")
                    .font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                    .multilineTextAlignment(.center)
                ZStack {
                    RoundedRectangle(cornerRadius: 20).fill(Color.white)
                        .shadow(color: .black.opacity(0.1), radius: 16, y: 6)
                    VStack(spacing: 10) {
                        Image(systemName: modeTYV == .passport ? "book.closed" : "person.text.rectangle")
                            .font(.system(size: 54, weight: .light))
                            .foregroundStyle(Color.tyvPrimary)
                        Text(modeTYV == .passport ? "护照示例版式" : "身份证示例版式")
                            .font(.system(size: 13, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                        Text("PDF扫描 会引导你拍摄正反面并自动裁边")
                            .font(.system(size: 10)).foregroundStyle(Color.tyvTextSecondary)
                    }
                }
                .frame(height: 210)
                .padding(.horizontal, 30)
                HStack(spacing: 20) {
                    modeButtonTYV("身份证", iconTYV: "person.text.rectangle", mode: .idCard)
                    modeButtonTYV("护照", iconTYV: "book.closed", mode: .passport)
                }
                Button {
                    modeSelectionTYV(modeTYV)
                } label: {
                    Text(modeTYV == .passport ? "扫描护照" : "扫描身份证")
                }
                .buttonStyle(TYVPrimaryButtonStyle())
                .padding(.horizontal, 30)
                Spacer()
            }
            .padding(.top, 12)
        }
    }

    private func modeButtonTYV(_ titleTYV: String, iconTYV: String, mode: ScannerTYVMode) -> some View {
        Button {
            modeTYV = mode
        } label: {
            VStack(spacing: 6) {
                Image(systemName: iconTYV).font(.system(size: 26))
                Text(titleTYV).font(.system(size: 12, weight: .medium))
            }
            .foregroundStyle(Color.tyvTextPrimary)
            .frame(width: 114, height: 88)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color.white))
            .overlay(RoundedRectangle(cornerRadius: 14)
                .stroke(modeTYV == mode ? Color.tyvIDBorder : Color.clear, lineWidth: 2))
        }
        .buttonStyle(.plain)
    }
}

struct IDCardTYVView: View {
    let modeTYV: ScannerTYVMode
    let imagesTYV: [UIImage]
    let onCloseTYV: () -> Void

    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @State private var frontImageTYV: UIImage?
    @State private var backImageTYV: UIImage?
    @State private var rotationTYV = 0
    @State private var filterIDTYV = "original"
    @State private var brightnessTYV = 0.0
    @State private var contrastTYV = 0.0
    @State private var cropInsetTYV = 0.0
    @State private var showFilterTYV = false
    @State private var isSavingTYV = false

    var body: some View {
        ZStack {
            Color.tyvMainBackground.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button { onCloseTYV() } label: {
                        Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold))
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    Text(modeTYV == .passport ? "护照" : "身份证").font(.system(size: 16, weight: .semibold))
                    Spacer()
                    if !subscriptionTYV.isPremiumTYV {
                        Image(systemName: "crown.fill").font(.system(size: 12)).foregroundStyle(Color.tyvPrimary)
                    }
                }
                .foregroundStyle(Color.tyvTextPrimary)
                .padding(.horizontal, 16).padding(.vertical, 10)
                ScrollView {
                    VStack(spacing: 14) {
                        cardTYV(titleTYV: "正面", imageTYV: frontImageTYV)
                        cardTYV(titleTYV: "反面", imageTYV: backImageTYV)
                    }
                    .padding(16)
                }
                toolbarTYV
            }
            if isSavingTYV {
                TYVBusyOverlay(titleTYV: "正在准备文档...", subtitleTYV: "即将完成")
            }
        }
        .onAppear {
            frontImageTYV = imagesTYV.first
            backImageTYV = imagesTYV.count > 1 ? imagesTYV[1] : nil
        }
        .sheet(isPresented: $showFilterTYV) {
            IDCardFilterTYV(filterIDTYV: $filterIDTYV, brightnessTYV: $brightnessTYV, contrastTYV: $contrastTYV)
        }
    }

    private func cardTYV(titleTYV: String, imageTYV: UIImage?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titleTYV).font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.tyvTextSecondary)
            if let imageTYV {
                Image(uiImage: processedTYV(imageTYV))
                    .resizable().aspectRatio(contentMode: .fit)
                    .frame(maxHeight: 190)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                RoundedRectangle(cornerRadius: 10).fill(Color.tyvCellBackground)
                    .frame(height: 160)
                    .overlay(Text("未拍摄").foregroundStyle(Color.tyvArrow))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .tyvCard(strokeTYV: false)
    }

    private var toolbarTYV: some View {
        HStack(spacing: 0) {
            idToolTYV("crop", "裁剪") {
                cropInsetTYV = cropInsetTYV >= 0.15 ? 0 : cropInsetTYV + 0.05
            }
            idToolTYV("camera.filters", "滤镜") { showFilterTYV = true }
            idToolTYV("rotate.right", "旋转") { rotationTYV = (rotationTYV + 90) % 360 }
            idToolTYV("square.and.arrow.down", "保存") { saveTYV() }
        }
        .padding(.vertical, 8)
        .background(Color.tyvPageBackground)
    }

    private func idToolTYV(_ iconTYV: String, _ titleTYV: String, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            VStack(spacing: 4) {
                Image(systemName: iconTYV).font(.system(size: 19))
                Text(titleTYV).font(.system(size: 10))
            }
            .foregroundStyle(Color.tyvTextPrimary)
            .frame(maxWidth: .infinity).frame(height: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func processedTYV(_ imageTYV: UIImage) -> UIImage {
        var processedTYV = ImageTYVRenderer.rotatedImageTYV(imageTYV, degreesTYV: rotationTYV)
        if cropInsetTYV > 0 {
            let quadTYV = [
                RecordTYVPoint(x: cropInsetTYV, y: cropInsetTYV),
                RecordTYVPoint(x: 1 - cropInsetTYV, y: cropInsetTYV),
                RecordTYVPoint(x: 1 - cropInsetTYV, y: 1 - cropInsetTYV),
                RecordTYVPoint(x: cropInsetTYV, y: 1 - cropInsetTYV)
            ]
            processedTYV = ImageTYVRenderer.croppedImageTYV(processedTYV, quadTYV: quadTYV)
        }
        return ImageTYVRenderer.filteredImageTYV(processedTYV, filterIDTYV: filterIDTYV, brightnessTYV: brightnessTYV, contrastTYV: contrastTYV)
    }

    private func saveTYV() {
        guard let frontImageTYV else { onCloseTYV(); return }
        isSavingTYV = true
        let frontTYV = processedTYV(frontImageTYV)
        let backTYV = backImageTYV.map { processedTYV($0) }
        var pageImagesTYV = [frontTYV]
        if let backTYV { pageImagesTYV.append(backTYV) }
        Task {
            await modelTYV.createDocumentFromImagesTYV(pageImagesTYV, nameTYV: modeTYV == .passport ? "护照扫描" : "证件扫描", fromGalleryTYV: false)
            isSavingTYV = false
            onCloseTYV()
        }
    }
}

struct IDCardFilterTYV: View {
    @Binding var filterIDTYV: String
    @Binding var brightnessTYV: Double
    @Binding var contrastTYV: Double
    @Environment(\.dismiss) private var dismissTYV

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(CatalogTYV.filtersTYV) { filterTYV in
                            Button {
                                filterIDTYV = filterTYV.id
                            } label: {
                                Text(filterTYV.nameTYV)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(filterIDTYV == filterTYV.id ? .white : Color.tyvTextPrimary)
                                    .padding(.horizontal, 14).padding(.vertical, 8)
                                    .background(Capsule().fill(filterIDTYV == filterTYV.id ? Color.tyvPrimary : Color.tyvCellBackground))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                Text("亮度 \(Int(brightnessTYV))").font(.system(size: 12))
                Slider(value: $brightnessTYV, in: -100...100).tint(Color.tyvPrimary)
                Text("对比度 \(Int(contrastTYV))").font(.system(size: 12))
                Slider(value: $contrastTYV, in: -100...100).tint(Color.tyvPrimary)
                Spacer()
            }
            .padding(16)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("完成") { dismissTYV() } } }
        }
        .presentationDetents([.height(300)])
    }
}
