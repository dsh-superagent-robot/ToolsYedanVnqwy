// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import StoreKit
import UIKit

struct SettingsTYVView: View {
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @State private var autoScanTYV = PreferencesTYV.autoScanEnabledTYV
    @State private var bannerDismissedTYV = PreferencesTYV.premiumBannerDismissedTYV
    @State private var restoreMessageTYV: String?
    @State private var showRestoreAlertTYV = false

    var body: some View {
        NavigationStack {
            List {
                if !subscriptionTYV.isPremiumTYV && !bannerDismissedTYV {
                    Section {
                        upgradeBannerTYV
                    }
                    .listRowInsets(EdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14))
                    .listRowBackground(Color.clear)
                }

                Section {
                    NavigationLink {
                        ScanSettingsTYVView().tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "camera.viewfinder", titleTYV: "扫描", detailTYV: "单张 / 批量 / 质量", tintTYV: Color.tyvPrimary)
                    }
                    Toggle(isOn: Binding(get: { autoScanTYV }, set: { newValueTYV in
                        autoScanTYV = newValueTYV
                        PreferencesTYV.autoScanEnabledTYV = newValueTYV
                    })) {
                        settingsRowTYV(iconTYV: "viewfinder", titleTYV: autoScanTYV ? "自动拍摄已开启" : "自动拍摄已关闭",
                                       detailTYV: "系统会自动检测文档并拍摄。", tintTYV: Color.tyvPrimary, showsChevronTYV: false)
                    }
                    .tint(Color.tyvPrimary)
                } header: {
                    TYVSectionTitle(titleTYV: "扫描设置")
                }

                Section {
                    NavigationLink {
                        PDFSettingsTYVView().tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "doc.richtext", titleTYV: "显示与 PDF", detailTYV: "图像质量、PDF 质量与纸张", tintTYV: Color.tyvPrimary)
                    }
                    NavigationLink {
                        PaperSizeListTYVView().tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "ruler", titleTYV: "纸张尺寸", detailTYV: PreferencesTYV.paperNameTYV, tintTYV: Color.tyvPrimary)
                    }
                    NavigationLink {
                        FileNameTYVView().tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "pencil.line", titleTYV: "文件命名", detailTYV: PreferencesTYV.resolvedFileNameTYV(tagTYV: "PDF扫描"), tintTYV: Color.tyvPrimary)
                    }
                } header: {
                    TYVSectionTitle(titleTYV: "PDF 与文件")
                }

                Section {
                    NavigationLink {
                        LanguageTYVView().tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "character.bubble", titleTYV: "OCR 语言", detailTYV: selectedLanguageNameTYV, tintTYV: Color.tyvPrimary)
                    }
                    NavigationLink {
                        RegionTYVView().tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "globe", titleTYV: "地区", detailTYV: CatalogTYV.regionNameTYV(forTYV: PreferencesTYV.regionTYV), tintTYV: Color.tyvPrimary)
                    }
                } header: {
                    TYVSectionTitle(titleTYV: "语言与地区")
                }

                Section {
                    Button {
                        actionsTYV.cloudShownTYV = true
                    } label: {
                        settingsRowTYV(iconTYV: "icloud", titleTYV: "iCloud 备份", detailTYV: "备份文档到 iCloud 云盘", tintTYV: Color.tyvPrimary)
                    }
                    .buttonStyle(.plain)
                } header: {
                    TYVSectionTitle(titleTYV: "云备份")
                }

                Section {
                    Button {
                        Task { @MainActor in
                            let resultTYV = await subscriptionTYV.restoreTYV()
                            restoreMessageTYV = subscriptionTYV.messageTYV ?? (resultTYV ? "已恢复购买权益。" : "未找到可恢复的订阅。")
                            showRestoreAlertTYV = true
                        }
                    } label: {
                        settingsRowTYV(iconTYV: "arrow.clockwise", titleTYV: "恢复购买", detailTYV: subscriptionTYV.isPremiumTYV ? "当前已是高级会员" : "恢复 App Store 购买", tintTYV: Color.tyvPrimary)
                    }
                    .buttonStyle(.plain)
                    NavigationLink {
                        SubscriptionManageTYVView().tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "crown", titleTYV: "管理订阅", detailTYV: subscriptionTYV.isPremiumTYV ? "You're now a Premium member." : "查看会员权益", tintTYV: Color.tyvPrimary)
                    }
                    NavigationLink {
                        LimitInfoTYVView().tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "list.bullet.rectangle", titleTYV: "额度说明", detailTYV: "免费额度与 Pro 权益对照", tintTYV: Color.tyvPrimary)
                    }
                } header: {
                    TYVSectionTitle(titleTYV: "订阅")
                }

                Section {
                    NavigationLink {
                        RateTYVView().tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "star", titleTYV: "评分", detailTYV: "在 App Store 上为我们评分", tintTYV: Color.tyvPrimary)
                    }
                    NavigationLink {
                        LegalTYVView(isPrivacyTYV: false).tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "doc.text", titleTYV: "服务条款", detailTYV: nil, tintTYV: Color.tyvPrimary)
                    }
                    NavigationLink {
                        LegalTYVView(isPrivacyTYV: true).tyvHidesTabBar()
                    } label: {
                        settingsRowTYV(iconTYV: "hand.raised", titleTYV: "隐私政策", detailTYV: nil, tintTYV: Color.tyvPrimary)
                    }
                    HStack {
                        settingsRowTYV(iconTYV: "info.circle", titleTYV: "版本", detailTYV: nil, tintTYV: Color.tyvPrimary, showsChevronTYV: false)
                        Spacer()
                        Text(versionTextTYV).font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                    }
                } header: {
                    TYVSectionTitle(titleTYV: "关于")
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color.tyvMainBackground.ignoresSafeArea())
            .navigationTitle("设置")
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .top, spacing: 0) {
                HStack {
                    Text("设置").font(.system(size: 26, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
                    Spacer()
                    Button { actionsTYV.openPaywallTYV(sourceTYV: "upgrade button") } label: {
                        Image(systemName: "crown.fill").foregroundStyle(Color.tyvPrimary).font(.system(size: 17))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("tyv.settings.crown")
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)
                .padding(.bottom, 4)
                .background(Color.tyvMainBackground)
            }
        }
        .alert("提示", isPresented: $showRestoreAlertTYV) {
            Button("好", role: .cancel) { }
        } message: {
            Text(restoreMessageTYV ?? "")
        }
        .onAppear {
            autoScanTYV = PreferencesTYV.autoScanEnabledTYV
            bannerDismissedTYV = PreferencesTYV.premiumBannerDismissedTYV
        }
    }

    private var selectedLanguageNameTYV: String {
        CatalogTYV.languagesTYV.first { $0.langTYV == PreferencesTYV.ocrLanguageTYV }?.nameTYV ?? "简体中文"
    }

    private var versionTextTYV: String {
        let versionTYV = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let buildTYV = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "Version \(versionTYV) (\(buildTYV))"
    }

    private var upgradeBannerTYV: some View {
        ZStack(alignment: .topTrailing) {
            Button {
                actionsTYV.openPaywallTYV(sourceTYV: "upgrade button")
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(.white)
                        .frame(width: 52, height: 52)
                        .background(Circle().fill(Color.white.opacity(0.18)))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("升级高级版").font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
                        Text("解锁无限扫描、OCR、签名与云备份").font(.system(size: 11)).foregroundStyle(.white.opacity(0.85))
                    }
                    Spacer()
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(LinearGradient(colors: [Color.tyvPrimary, Color.tyvSecondary], startPoint: .topLeading, endPoint: .bottomTrailing))
                )
            }
            .buttonStyle(.plain)
            Button {
                bannerDismissedTYV = true
                PreferencesTYV.premiumBannerDismissedTYV = true
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Color.black.opacity(0.2)))
            }
            .buttonStyle(.plain)
            .padding(8)
        }
    }

    private func settingsRowTYV(iconTYV: String, titleTYV: String, detailTYV: String?, tintTYV: Color, showsChevronTYV: Bool = true) -> some View {
        HStack(spacing: 12) {
            Image(systemName: iconTYV)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(tintTYV)
                .frame(width: 28, height: 28)
                .background(RoundedRectangle(cornerRadius: 7).fill(tintTYV.opacity(0.12)))
            VStack(alignment: .leading, spacing: 2) {
                Text(titleTYV).font(.system(size: 15, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                if let detailTYV, !detailTYV.isEmpty {
                    Text(detailTYV).font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary).lineLimit(1)
                }
            }
            Spacer()
        }
        .contentShape(Rectangle())
    }
}

// MARK: - 扫描设置

struct ScanSettingsTYVView: View {
    @State private var autoScanTYV = PreferencesTYV.autoScanEnabledTYV
    @State private var showQualityTYV = false
    @EnvironmentObject private var actionsTYV: AppTYVActions

    var body: some View {
        List {
            Section {
                Button {
                    actionsTYV.openScannerTYV(mode: .single)
                } label: {
                    settingLineTYV("单张扫描", "SINGLE", "camera.viewfinder")
                }
                .buttonStyle(.plain)
                Button {
                    actionsTYV.openScannerTYV(mode: .multi)
                } label: {
                    settingLineTYV("批量扫描", "MULTI", "camera.on.rectangle")
                }
                .buttonStyle(.plain)
                Button {
                    showQualityTYV = true
                } label: {
                    settingLineTYV("扫描质量", "图片质量 / PDF 质量 / 图片大小", "slider.horizontal.3")
                }
                .buttonStyle(.plain)
                Toggle(isOn: Binding(get: { autoScanTYV }, set: { newValueTYV in
                    autoScanTYV = newValueTYV
                    PreferencesTYV.autoScanEnabledTYV = newValueTYV
                })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(autoScanTYV ? "自动拍摄已开启" : "自动拍摄已关闭")
                            .font(.system(size: 15, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                        Text("选择自动或手动模式").font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                        Text("系统会自动检测文档并拍摄。")
                            .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                    }
                }
                .tint(Color.tyvPrimary)
            } footer: {
                Text("开启后，备注将添加到生成的 PDF。")
            }
        }
        .background(Color.tyvMainBackground.ignoresSafeArea())
        .navigationTitle("扫描")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showQualityTYV) {
            ScanQualityTYVView()
                .environmentObject(actionsTYV)
        }
    }

    private func settingLineTYV(_ titleTYV: String, _ subtitleTYV: String, _ iconTYV: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: iconTYV).foregroundStyle(Color.tyvPrimary).frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(titleTYV).font(.system(size: 15, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                Text(subtitleTYV).font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(Color.tyvArrow)
        }
        .contentShape(Rectangle())
    }
}

struct ScanQualityTYVView: View {
    @Environment(\.dismiss) private var dismissTYV
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @State private var imageQualityTYV = PreferencesTYV.imageQualityTYV
    @State private var pdfQualityTYV = PreferencesTYV.pdfQualityTYV
    @State private var sizeIndexTYV = PreferencesTYV.imageSizeIndexTYV
    @State private var premiumMessageTYV: String?

    private let labelsTYV = ["图片大小：30%", "图片大小：50%", "图片大小：70%", "图片大小：100%"]

    var body: some View {
        NavigationStack {
            List {
                Section("图片质量") {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("图片质量：\(imageQualityTYV)").font(.system(size: 14, weight: .medium))
                            Spacer()
                            if imageQualityTYV >= 100 { Text("高清").font(.system(size: 11)).foregroundStyle(Color.tyvPrimary) }
                        }
                        Slider(value: Binding(get: { Double(imageQualityTYV) }, set: { newValueTYV in
                            let steppedTYV = Int((newValueTYV / 10).rounded()) * 10
                            if steppedTYV >= 100 && !subscriptionTYV.isPremiumTYV {
                                premiumMessageTYV = "最高画质为高级会员功能"
                                return
                            }
                            imageQualityTYV = steppedTYV
                            PreferencesTYV.imageQualityTYV = steppedTYV
                        }), in: 30...100, step: 10)
                        .tint(Color.tyvPrimary)
                    }
                }
                Section("PDF 质量") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("PDF 质量：\(pdfQualityTYV)").font(.system(size: 14, weight: .medium))
                        Slider(value: Binding(get: { Double(pdfQualityTYV) }, set: { newValueTYV in
                            let steppedTYV = Int((newValueTYV / 10).rounded()) * 10
                            if steppedTYV >= 100 && !subscriptionTYV.isPremiumTYV {
                                premiumMessageTYV = "最高 PDF 画质为高级会员功能"
                                return
                            }
                            pdfQualityTYV = steppedTYV
                            PreferencesTYV.pdfQualityTYV = steppedTYV
                        }), in: 30...100, step: 10).alert("提示", isPresented: Binding(get: { premiumMessageTYV != nil }, set: { if !$0 { premiumMessageTYV = nil } })) {
                            Button("好", role: .cancel) { premiumMessageTYV = nil }
                        } message: {
                            Text(premiumMessageTYV ?? "")
                        }
                        .tint(Color.tyvPrimary)
                    }
                }
                Section("图片大小") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(labelsTYV[min(max(sizeIndexTYV, 0), 3)]).font(.system(size: 14, weight: .medium))
                        Slider(value: Binding(get: { Double(sizeIndexTYV) }, set: { newValueTYV in
                            let indexTYV = Int(newValueTYV.rounded())
                            guard indexTYV != sizeIndexTYV else { return }
                            if indexTYV == 3 && !subscriptionTYV.isPremiumTYV {
                                premiumMessageTYV = "最高画质为高级会员功能"
                                return
                            }
                            sizeIndexTYV = indexTYV
                            PreferencesTYV.imageSizeIndexTYV = indexTYV
                            PreferencesTYV.imageSizeRatioTYV = PreferencesTYV.imageSizeRatiosTYV[indexTYV]
                            let previewTYV = PreferencesTYV.imageSizePreviewSizesTYV[indexTYV]
                            PreferencesTYV.imageQualitySizeWidthTYV = previewTYV.0
                            PreferencesTYV.imageQualitySizeHeightTYV = previewTYV.1
                        }), in: 0...3, step: 1)
                        .tint(Color.tyvPrimary)
                        GeometryReader { geometryTYV in
                            let ratioTYV = 0.6 + 0.4 * Double(sizeIndexTYV) / 3.0
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.tyvPrimary.opacity(0.14))
                                .frame(width: geometryTYV.size.width * ratioTYV, height: 76)
                                .overlay(
                                    Text("预览 \(PreferencesTYV.imageSizePreviewSizesTYV[min(max(sizeIndexTYV, 0), 3)].0) × \(PreferencesTYV.imageSizePreviewSizesTYV[min(max(sizeIndexTYV, 0), 3)].1)")
                                        .font(.system(size: 11, weight: .medium)).foregroundStyle(Color.tyvPrimary)
                                )
                        }
                        .frame(height: 80)
                        if sizeIndexTYV == 3 {
                            Text("最高画质为高级会员功能")
                                .font(.system(size: 11)).foregroundStyle(Color.tyvPrimary)
                        }
                    }
                }
            }
            .navigationTitle("扫描质量")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("返回") { dismissTYV() } }
            }
            .onAppear {
                if sizeIndexTYV != PreferencesTYV.imageSizeIndexTYV { sizeIndexTYV = PreferencesTYV.imageSizeIndexTYV }
            }
        }
    }
}

// MARK: - PDF 设置

struct PDFSettingsTYVView: View {
    @Environment(\.dismiss) private var dismissTYV
    @State private var imageQualityTYV = PreferencesTYV.imageQualityTYV
    @State private var pdfQualityTYV = PreferencesTYV.pdfQualityTYV
    @State private var watermarkTextTYV = PreferencesTYV.watermarkTextTYV

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("显示与 PDF").font(.system(size: 26, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
                Text("开启后，备注将添加到生成的 PDF。")
                    .font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                qualityRowTYV(titleTYV: "图片质量：\(imageQualityTYV)", valueTYV: $imageQualityTYV, keyTYV: "imageQuality")
                qualityRowTYV(titleTYV: "PDF 质量：\(pdfQualityTYV)", valueTYV: $pdfQualityTYV, keyTYV: "pdfQuality")
                VStack(alignment: .leading, spacing: 6) {
                    Text("水印文字").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                    TextField("输入水印文字，留空表示不添加", text: $watermarkTextTYV)
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 8).fill(Color.tyvCellBackground))
                        .onChange(of: watermarkTextTYV) { newValueTYV in
                            PreferencesTYV.watermarkTextTYV = newValueTYV
                        }
                }
                NavigationLink {
                    PaperSizeListTYVView()
                } label: {
                    HStack {
                        Text("纸张尺寸").font(.system(size: 15, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                        Spacer()
                        Text(PreferencesTYV.paperNameTYV).font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
                        Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(Color.tyvArrow)
                    }
                    .padding(14)
                    .tyvCard(strokeTYV: false)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                NavigationLink {
                    FileNameTYVView()
                } label: {
                    HStack {
                        Text("文档名").font(.system(size: 15, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                        Spacer()
                        Text(PreferencesTYV.resolvedFileNameTYV(tagTYV: "PDF扫描")).font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary).lineLimit(1)
                        Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(Color.tyvArrow)
                    }
                    .padding(14)
                    .tyvCard(strokeTYV: false)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Spacer()
            }
            .padding(16)
        }
        .background(Color.tyvMainBackground.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .top, spacing: 0) {
            // PDF 设置页只有一套自定义顶部导航与唯一返回入口。
            HStack {
                Button { dismissTYV() } label: {
                    Image(systemName: "chevron.left").font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color.tyvTextPrimary).frame(width: 38, height: 38)
                }
                Text("显示与 PDF").font(.system(size: 17, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color.tyvMainBackground)
        }
    }

    private func qualityRowTYV(titleTYV: String, valueTYV: Binding<Int>, keyTYV: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(titleTYV).font(.system(size: 14, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
            Slider(value: Binding(get: { Double(valueTYV.wrappedValue) }, set: { newValueTYV in
                let steppedTYV = Int((newValueTYV / 10).rounded()) * 10
                valueTYV.wrappedValue = steppedTYV
                UserDefaults.standard.set(steppedTYV, forKey: keyTYV)
            }), in: 30...100, step: 10)
            .tint(Color.tyvPrimary)
        }
        .padding(14)
        .tyvCard(strokeTYV: false)
    }
}

// MARK: - 纸张尺寸

struct CustomPaperTYV: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var nameTYV: String
    var mmWidthTYV: Double
    var mmHeightTYV: Double
}

enum PaperTYVStore {
    static let keyTYV = "custom_paper_sizes"

    static func loadTYV() -> [CustomPaperTYV] {
        guard let dataTYV = UserDefaults.standard.data(forKey: keyTYV),
              let listTYV = try? JSONDecoder().decode([CustomPaperTYV].self, from: dataTYV) else { return [] }
        return listTYV
    }

    static func saveTYV(_ listTYV: [CustomPaperTYV]) {
        if let dataTYV = try? JSONEncoder().encode(listTYV) {
            UserDefaults.standard.set(dataTYV, forKey: keyTYV)
        }
    }

    static func allSizesTYV() -> [PaperTYVSize] {
        let customTYV = loadTYV().enumerated().map { indexTYV, customTYV in
            PaperTYVSize(
                id: 1000 + indexTYV,
                nameTYV: customTYV.nameTYV,
                pixWidthTYV: (customTYV.mmWidthTYV / 25.4 * 72).rounded(),
                pixHeightTYV: (customTYV.mmHeightTYV / 25.4 * 72).rounded(),
                mmWidthTYV: customTYV.mmWidthTYV,
                mmHeightTYV: customTYV.mmHeightTYV,
                inWidthTYV: customTYV.mmWidthTYV / 25.4,
                inHeightTYV: customTYV.mmHeightTYV / 25.4
            )
        }
        return CatalogTYV.paperSizesTYV + customTYV
    }
}

struct PaperSizeListTYVView: View {
    @Environment(\.dismiss) private var dismissTYV
    @State private var sizesTYV = PaperTYVStore.allSizesTYV()
    @State private var selectedNameTYV = PreferencesTYV.paperNameTYV
    @State private var showAddTYV = false

    var body: some View {
        List {
            ForEach(sizesTYV) { sizeTYV in
                Button {
                    selectedNameTYV = sizeTYV.nameTYV
                    PreferencesTYV.paperNameTYV = sizeTYV.nameTYV
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(sizeTYV.nameTYV).font(.system(size: 15, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                            Text("\(Int(sizeTYV.pixWidthTYV)) × \(Int(sizeTYV.pixHeightTYV)) pt · \(String(format: "%.1f", sizeTYV.mmWidthTYV)) × \(String(format: "%.1f", sizeTYV.mmHeightTYV)) mm")
                                .font(.system(size: 10)).foregroundStyle(Color.tyvTextSecondary)
                        }
                        Spacer()
                        if selectedNameTYV == sizeTYV.nameTYV {
                            Image(systemName: "checkmark").foregroundStyle(Color.tyvPrimary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .navigationTitle("纸张尺寸")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showAddTYV = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showAddTYV) {
            CustomPaperEditorTYV { nameTYV, widthTYV, heightTYV in
                var listTYV = PaperTYVStore.loadTYV()
                listTYV.append(CustomPaperTYV(nameTYV: nameTYV, mmWidthTYV: widthTYV, mmHeightTYV: heightTYV))
                PaperTYVStore.saveTYV(listTYV)
                sizesTYV = PaperTYVStore.allSizesTYV()
                showAddTYV = false
            }
        }
    }
}

struct CustomPaperEditorTYV: View {
    let onSaveTYV: (String, Double, Double) -> Void
    @Environment(\.dismiss) private var dismissTYV
    @State private var nameTYV = ""
    @State private var widthTYV = ""
    @State private var heightTYV = ""
    @State private var errorTYV: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("名称") { TextField("自定义尺寸名称", text: $nameTYV) }
                Section("宽度（毫米）") { TextField("宽度", text: $widthTYV).keyboardType(.decimalPad) }
                Section("高度（毫米）") { TextField("高度", text: $heightTYV).keyboardType(.decimalPad) }
                if let errorTYV { TYVErrorBanner(messageTYV: errorTYV) }
            }
            .navigationTitle("新增自定义尺寸")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("取消") { dismissTYV() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") {
                        let trimmedTYV = nameTYV.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmedTYV.isEmpty else { errorTYV = "请输入尺寸名称"; return }
                        guard let wTYV = Double(widthTYV), let hTYV = Double(heightTYV), wTYV > 0, hTYV > 0 else {
                            errorTYV = "请输入有效的宽高"; return
                        }
                        onSaveTYV(trimmedTYV, wTYV, hTYV)
                    }
                }
            }
        }
    }
}

// MARK: - 文件命名

struct FileNameTYVView: View {
    @Environment(\.dismiss) private var dismissTYV
    @State private var templateTYV = PreferencesTYV.fileNameTemplateTYV
    @State private var previewNameTYV = PreferencesTYV.resolvedFileNameTYV(tagTYV: "PDF扫描")

    private let presetsTYV = [
        "[:tag].[:year].[:month].[:day].[:hour].[:minute].[:second]",
        "[:tag]_[:year][:month][:day]",
        "扫描文档_[:year][:month][:day]_[:hour][:minute]",
        "[:tag]"
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("当前名称").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                Text(previewNameTYV).font(.system(size: 14, weight: .medium)).foregroundStyle(Color.tyvPrimary)
                    .padding(12).frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.tyvCellBackground))
                Text("命名模板").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                TextField("输入命名模板", text: $templateTYV)
                    .padding(10)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color.tyvCellBackground))
                    .onChange(of: templateTYV) { newValueTYV in
                        PreferencesTYV.fileNameTemplateTYV = newValueTYV
                        previewNameTYV = PreferencesTYV.resolvedFileNameTYV(tagTYV: "PDF扫描")
                    }
                Text("可用占位符：[:tag]、[:year]、[:month]、[:day]、[:hour]、[:minute]、[:second]")
                    .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                Text("预设模板").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                ForEach(presetsTYV, id: \.self) { presetTYV in
                    Button {
                        templateTYV = presetTYV
                        PreferencesTYV.fileNameTemplateTYV = presetTYV
                        previewNameTYV = PreferencesTYV.resolvedFileNameTYV(tagTYV: "PDF扫描")
                    } label: {
                        HStack {
                            Text(presetTYV).font(.system(size: 12, design: .monospaced)).foregroundStyle(Color.tyvTextPrimary)
                            Spacer()
                            if templateTYV == presetTYV { Image(systemName: "checkmark").foregroundStyle(Color.tyvPrimary) }
                        }
                        .padding(10)
                        .tyvCard(strokeTYV: false, cornerTYV: 10)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                HStack(spacing: 12) {
                    Button("清空") {
                        templateTYV = PreferencesTYV.defaultFileNameTemplateTYV
                        PreferencesTYV.fileNameTemplateTYV = templateTYV
                        previewNameTYV = PreferencesTYV.resolvedFileNameTYV(tagTYV: "PDF扫描")
                    }
                    .buttonStyle(TYVPrimaryButtonStyle(filledTYV: false))
                    Button("保存") {
                        PreferencesTYV.fileNameTemplateTYV = templateTYV.isEmpty ? PreferencesTYV.defaultFileNameTemplateTYV : templateTYV
                        PreferencesTYV.lastDocumentNameTYV = PreferencesTYV.resolvedFileNameTYV(tagTYV: "PDF扫描")
                        dismissTYV()
                    }
                    .buttonStyle(TYVPrimaryButtonStyle())
                }
            }
            .padding(16)
        }
        .background(Color.tyvMainBackground.ignoresSafeArea())
        .navigationTitle("文件命名")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar { ToolbarItem(placement: .topBarLeading) { Button("返回") { dismissTYV() } } }
    }
}

// MARK: - 语言与地区

struct LanguageTYVView: View {
    @Environment(\.dismiss) private var dismissTYV
    @State private var selectedTYV = PreferencesTYV.ocrLanguageTYV

    var body: some View {
        List {
            ForEach(CatalogTYV.languagesTYV) { languageTYV in
                Button {
                    selectedTYV = languageTYV.langTYV
                    PreferencesTYV.ocrLanguageTYV = languageTYV.langTYV
                    dismissTYV()
                } label: {
                    HStack {
                        Text(languageTYV.nameTYV).foregroundStyle(Color.tyvTextPrimary)
                        Spacer()
                        if selectedTYV == languageTYV.langTYV {
                            Image(systemName: "checkmark").foregroundStyle(Color.tyvPrimary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .navigationTitle("OCR 语言")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct RegionTYVView: View {
    @Environment(\.dismiss) private var dismissTYV
    @State private var selectedTYV = PreferencesTYV.regionTYV
    @State private var queryTYV = ""

    var body: some View {
        List {
            ForEach(filteredRegionsTYV, id: \.self) { codeTYV in
                Button {
                    selectedTYV = codeTYV
                    PreferencesTYV.regionTYV = codeTYV
                    dismissTYV()
                } label: {
                    HStack {
                        Text(CatalogTYV.regionNameTYV(forTYV: codeTYV)).foregroundStyle(Color.tyvTextPrimary)
                        Spacer()
                        if selectedTYV == codeTYV {
                            Image(systemName: "checkmark").foregroundStyle(Color.tyvPrimary)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .searchable(text: $queryTYV, prompt: "搜索地区")
        .navigationTitle("地区")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var filteredRegionsTYV: [String] {
        let allTYV = CatalogTYV.regionCodesTYV
        guard !queryTYV.isEmpty else { return allTYV }
        return allTYV.filter { CatalogTYV.regionNameTYV(forTYV: $0).localizedCaseInsensitiveContains(queryTYV) }
    }
}

// MARK: - 评分 / 条款 / 额度说明

struct RateTYVView: View {
    @Environment(\.openURL) private var openURLTYV
    @State private var messageTYV: String?

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "star.fill").font(.system(size: 44)).foregroundStyle(Color.tyvPrimary)
            Text("喜欢使用 PDF扫描 吗？").font(.system(size: 20, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
            Text("我们正在持续改进应用，欢迎在 App Store 为我们评分。")
                .font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
                .multilineTextAlignment(.center)
            Button("前往商店评分") {
                if let urlTYV = URL(string: "https://apps.apple.com/app/id6846945037?action=write-review") {
                    openURLTYV(urlTYV)
                }
                PreferencesTYV.hasRatedTYV = true
            }
            .buttonStyle(TYVPrimaryButtonStyle())
            Button("以后再说") {
                PreferencesTYV.hasRatedTYV = true
            }
            .font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
            if let messageTYV { Text(messageTYV).font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary) }
            Spacer()
        }
        .padding(24)
        .background(Color.tyvMainBackground.ignoresSafeArea())
        .navigationTitle("评分")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct LegalTYVView: View {
    let isPrivacyTYV: Bool
    @Environment(\.dismiss) private var dismissTYV

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(isPrivacyTYV ? "隐私政策" : "服务条款")
                    .font(.system(size: 24, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
                Text(privacyLinkTYV).font(.system(size: 12)).foregroundStyle(Color.tyvPrimary)
                ForEach(paragraphsTYV, id: \.self) { paragraphTYV in
                    Text(paragraphTYV).font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
                        .lineSpacing(4)
                }
            }
            .padding(18)
        }
        .background(Color.tyvPageBackground.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { Button("返回") { dismissTYV() } }
        }
    }

    private var privacyLinkTYV: String {
        "https://dfctzyy.com/pdfsaomiao/privacy.html"
    }

    private var paragraphsTYV: [String] {
        if isPrivacyTYV {
            return [
                "PDF扫描 重视你的隐私。我们不会要求你注册或登录任何应用账号，应用内文档、扫描件与识别结果默认保存在本机。",
                "相机权限仅用于拍摄并扫描文档，相册权限仅用于导入图片以及将扫描结果保存到相册。",
                "使用 Ask AI 文档问答时，你选择的内容会发送至服务端转发的第三方模型服务以生成回答；我们不会在日志中记录你的原文、完整回答或密钥。",
                "iCloud 备份仅在你主动开启并已登录系统 iCloud 账号时使用系统云盘能力，用于保存你选择的文档导出文件。",
                "订阅与恢复购买由系统 App Store 处理，我们不会收集你的支付信息。",
                "如需了解更多信息，请访问项目隐私链接：\(privacyLinkTYV)"
            ]
        }
        return [
            "欢迎使用 PDF扫描。本应用提供文档扫描、图片导入、编辑、OCR 文字识别、PDF 导出、分享与云备份等功能。",
            "高级会员订阅通过系统 App Store 自动续期，你可以随时在系统设置中管理或取消订阅。恢复购买仅恢复当前 Apple 账户下的有效订阅。",
            "应用内不使用任何应用账号登录、注册或第三方账号登录；购买流程不需要应用内账号。",
            "你应对导入、拍摄、识别与导出的文档内容拥有合法权利，不得用于侵犯他人隐私或其他违法用途。",
            "对于因设备、网络、系统权限或第三方服务异常导致的功能不可用，我们会尽力修复并在应用内给出提示。"
        ]
    }
}

struct LimitInfoTYVView: View {
    @EnvironmentObject private var actionsTYV: AppTYVActions

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("免费额度与 Pro 权益").font(.system(size: 22, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
                ForEach(QuotaTYVKind.allCases, id: \.self) { kindTYV in
                    HStack {
                        Text(kindTYV.titleTYV).font(.system(size: 14, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                        Spacer()
                        Text("Pro 无限使用").font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
                    }
                    .padding(12)
                    .tyvCard(strokeTYV: false, cornerTYV: 10)
                }
                Text("免费用户可使用基础扫描与本地功能；OCR 每安装可免费使用 3 次，滤镜每安装可免费使用 5 次。")
                    .font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                Button("开始免费试用") {
                    actionsTYV.openPaywallTYV(sourceTYV: "limit")
                }
                .buttonStyle(TYVPrimaryButtonStyle())
            }
            .padding(16)
        }
        .background(Color.tyvMainBackground.ignoresSafeArea())
        .navigationTitle("额度说明")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 订阅管理 / 取消挽留

struct SubscriptionManageTYVView: View {
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @Environment(\.openURL) private var openURLTYV
    @State private var showRetentionTYV = false
    @State private var showCancelledTYV = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    Image(systemName: subscriptionTYV.isPremiumTYV ? "crown.fill" : "crown")
                        .font(.system(size: 28)).foregroundStyle(Color.tyvPrimary)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(subscriptionTYV.isPremiumTYV ? "高级会员生效中" : "尚未订阅高级会员")
                            .font(.system(size: 17, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                        Text(subscriptionTYV.isPremiumTYV ? "You're now a Premium member." : "订阅后可解锁全部高级功能")
                            .font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                    }
                }
                .padding(16).frame(maxWidth: .infinity, alignment: .leading).tyvCard(strokeTYV: false)

                Button {
                    if let urlTYV = URL(string: "https://apps.apple.com/account/subscriptions") { openURLTYV(urlTYV) }
                } label: {
                    HStack {
                        Image(systemName: "arrow.up.right.square")
                        Text("在 App Store 管理订阅")
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 12))
                    }
                    .font(.system(size: 14, weight: .medium)).foregroundStyle(Color.tyvTextPrimary)
                    .padding(14).tyvCard(strokeTYV: false)
                }
                .buttonStyle(.plain)

                if subscriptionTYV.isPremiumTYV {
                    Button("取消订阅") { showRetentionTYV = true }
                        .font(.system(size: 14, weight: .medium)).foregroundStyle(Color.tyvError)
                        .frame(maxWidth: .infinity).frame(height: 48)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color.tyvError.opacity(0.08)))
                } else {
                    Button("升级高级版") { actionsTYV.openPaywallTYV(sourceTYV: "upgrade button") }
                        .buttonStyle(TYVPrimaryButtonStyle())
                }
            }
            .padding(16)
        }
        .background(Color.tyvMainBackground.ignoresSafeArea())
        .navigationTitle("管理订阅")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showRetentionTYV) {
            SubscriptionRetentionTYVView(
                onKeepTYV: {
                    showRetentionTYV = false
                    Task { _ = await subscriptionTYV.purchaseTYV(planTYV: subscriptionTYV.selectedPlanTYV) }
                },
                onCancelTYV: {
                    showRetentionTYV = false
                    showCancelledTYV = true
                }
            )
            .environmentObject(subscriptionTYV)
        }
        .sheet(isPresented: $showCancelledTYV) {
            SubscriptionCancelledTYVView()
                .environmentObject(subscriptionTYV)
        }
    }
}

struct SubscriptionRetentionTYVView: View {
    let onKeepTYV: () -> Void
    let onCancelTYV: () -> Void
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @State private var remainingSecondsTYV = 15 * 60
    @State private var timerTYV: Timer?

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "crown.fill").font(.system(size: 40)).foregroundStyle(Color.tyvPrimary)
            Text("等等，确定要取消订阅吗？").font(.system(size: 21, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
                .multilineTextAlignment(.center)
            Text("你仍可以 \(subscriptionTYV.priceTYV(forTYV: subscriptionTYV.selectedPlanTYV)) / \(subscriptionTYV.selectedPlanTYV.periodTYV) 继续享受无限扫描、OCR 与云备份。")
                .font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary).multilineTextAlignment(.center)
            Text(String(format: "%02d:%02d", remainingSecondsTYV / 60, remainingSecondsTYV % 60))
                .font(.system(size: 32, weight: .bold, design: .monospaced)).foregroundStyle(Color.tyvPrimary)
            Button("继续购买") { onKeepTYV() }
                .buttonStyle(TYVPrimaryButtonStyle())
            Button("确认取消订阅") { onCancelTYV() }
                .font(.system(size: 14, weight: .medium)).foregroundStyle(Color.tyvError)
            Button("关闭") { onKeepTYV() }
                .font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
        }
        .padding(24)
        .onAppear {
            timerTYV = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                if remainingSecondsTYV > 0 { remainingSecondsTYV -= 1 }
            }
        }
        .onDisappear { timerTYV?.invalidate(); timerTYV = nil }
    }
}

struct SubscriptionCancelledTYVView: View {
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @Environment(\.dismiss) private var dismissTYV

    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "checkmark.circle").font(.system(size: 44)).foregroundStyle(Color.tyvPrimary)
            Text("订阅已取消").font(.system(size: 21, weight: .bold)).foregroundStyle(Color.tyvTextPrimary)
            Text("你可以在系统订阅管理中确认最终状态。随时欢迎重新订阅，继续使用高级功能。")
                .font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary).multilineTextAlignment(.center)
            Button("重新订阅") {
                Task { _ = await subscriptionTYV.purchaseTYV(planTYV: subscriptionTYV.selectedPlanTYV) }
                dismissTYV()
            }
            .buttonStyle(TYVPrimaryButtonStyle())
            Button("关闭") { dismissTYV() }
                .font(.system(size: 13)).foregroundStyle(Color.tyvTextSecondary)
        }
        .padding(24)
    }
}
