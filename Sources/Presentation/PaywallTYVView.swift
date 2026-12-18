// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI

struct PaywallTYVView: View {
    let sourceTYV: String
    let requestTYV: PaywallTYVRequest?
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @Environment(\.dismiss) private var dismissTYV

    var body: some View {
        PaywallTYVContent(
            sourceTYV: sourceTYV,
            showsCloseTYV: true,
            closeActionTYV: {
                modelTYV.clearPaywallTYV()
                dismissTYV()
            },
            purchaseCompletedTYV: { successTYV in
                let pendingActionTYV = (successTYV && subscriptionTYV.isPremiumTYV)
                    ? modelTYV.takePendingActionTYV(requestIDTYV: requestTYV?.id ?? UUID(), isPremiumTYV: true)
                    : nil
                modelTYV.clearPaywallTYV()
                dismissTYV()
                // 仅在购买或恢复成功并关闭订阅页完成后，续接原操作一次。
                if let pendingActionTYV {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        pendingActionTYV()
                    }
                }
            }
        )
        .environmentObject(subscriptionTYV)
        .interactiveDismissDisabled(false)
    }
}

struct PaywallTYVContent: View {
    let sourceTYV: String
    var showsCloseTYV: Bool = false
    var isOnboardingTYV: Bool = false
    var closeActionTYV: () -> Void = {}
    var purchaseCompletedTYV: (Bool) -> Void = { _ in }
    var skipActionTYV: (() -> Void)? = nil

    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @State private var termsShownTYV = false
    @State private var privacyShownTYV = false
    @State private var restoredMessageTYV: String?

    private let benefitsTYV: [(String, String, String)] = [
        ("doc.viewfinder", "无限扫描", "多页批量与高清输出"),
        ("text.viewfinder", "OCR 文字识别", "识别结果可复制与导出"),
        ("signature", "签名与水印", "手写、日期、图片签名"),
        ("wand.and.stars", "全部滤镜", "专业滤镜与自动增强"),
        ("icloud", "云端备份", "iCloud 同步备份"),
        ("square.and.arrow.up", "无水印导出", "PDF 与图片原画质")
    ]

    var body: some View {
        GeometryReader { geometryTYV in
            let compactTYV = geometryTYV.size.height < 720
            VStack(spacing: 0) {
                ZStack(alignment: .topTrailing) {
                    heroTYV(compactTYV: compactTYV, widthTYV: geometryTYV.size.width)
                    if showsCloseTYV {
                        TYVCloseButton(actionTYV: closeActionTYV)
                            .padding(.top, 10)
                            .padding(.trailing, 16)
                            .accessibilityIdentifier("tyv.paywall.close")
                    }
                }
                VStack(alignment: .leading, spacing: compactTYV ? 10 : 14) {
                    Text("升级到 PDF扫描 高级版")
                        .font(.system(size: compactTYV ? 22 : 25, weight: .bold))
                        .foregroundStyle(Color.tyvPayTitle)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Text("一次订阅，解锁全部文档能力")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.tyvTextSecondary)

                    benefitsGridTYV(compactTYV: compactTYV)
                    plansTYV(compactTYV: compactTYV)
                    purchaseAreaTYV(compactTYV: compactTYV)
                    footerTYV
                }
                .padding(.horizontal, 20)
                .padding(.top, compactTYV ? 10 : 16)
                .padding(.bottom, max(8, geometryTYV.safeAreaInsets.bottom + 6))
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.tyvPageBackground)
            }
            .frame(width: geometryTYV.size.width, height: geometryTYV.size.height)
            .background(Color.tyvPageBackground.ignoresSafeArea())
        }
        .ignoresSafeArea(edges: .top)
        .sheet(isPresented: $termsShownTYV) { LegalTYVView(isPrivacyTYV: false) }
        .sheet(isPresented: $privacyShownTYV) { LegalTYVView(isPrivacyTYV: true) }
        .alert("提示", isPresented: Binding(get: { restoredMessageTYV != nil }, set: { if !$0 { restoredMessageTYV = nil } })) {
            Button("好", role: .cancel) { restoredMessageTYV = nil }
        } message: {
            Text(restoredMessageTYV ?? "")
        }
        .onAppear {
            subscriptionTYV.sourceTYV = sourceTYV
        }
    }

    private func heroTYV(compactTYV: Bool, widthTYV: CGFloat) -> some View {
        ZStack {
            LinearGradient(
                colors: [Color.tyvPrimary.opacity(0.95), Color.tyvSecondary.opacity(0.85), Color.tyvPayTitle],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Circle().fill(Color.white.opacity(0.12)).frame(width: 230).offset(x: widthTYV * 0.28, y: -40)
            Circle().fill(Color.white.opacity(0.08)).frame(width: 160).offset(x: -widthTYV * 0.3, y: 40)
            HStack(spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .fill(Color.white.opacity(0.2))
                        .frame(width: compactTYV ? 92 : 112, height: compactTYV ? 112 : 136)
                        .rotationEffect(.degrees(-7))
                    Image(systemName: "doc.text.viewfinder")
                        .font(.system(size: compactTYV ? 42 : 52, weight: .light))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("无限扫描 · 专业导出")
                        .font(.system(size: compactTYV ? 16 : 18, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("去水印 · OCR · 云备份")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.85))
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill").font(.system(size: 12))
                        Text("一次付费，全家桶体验").font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.white.opacity(0.2)))
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, compactTYV ? 34 : 44)
        }
        .frame(height: compactTYV ? 170 : 210)
        .clipped()
    }

    private func benefitsGridTYV(compactTYV: Bool) -> some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: compactTYV ? 7 : 9) {
            ForEach(benefitsTYV, id: \.0) { benefitTYV in
                HStack(spacing: 8) {
                    Image(systemName: benefitTYV.0)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.tyvPrimary)
                        .frame(width: 26, height: 26)
                        .background(Circle().fill(Color.tyvPrimary.opacity(0.1)))
                    VStack(alignment: .leading, spacing: 1) {
                        Text(benefitTYV.1).font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary).lineLimit(1)
                        Text(benefitTYV.2).font(.system(size: 10)).foregroundStyle(Color.tyvTextSecondary).lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, compactTYV ? 5 : 7)
                .frame(height: compactTYV ? 38 : 44)
                .tyvCard(strokeTYV: false, cornerTYV: 11)
            }
        }
    }

    private func plansTYV(compactTYV: Bool) -> some View {
        HStack(spacing: 10) {
            planCardTYV(.yearly, compactTYV: compactTYV)
            planCardTYV(.weekly, compactTYV: compactTYV)
        }
    }

    private func planCardTYV(_ planTYV: SubscriptionTYVPlan, compactTYV: Bool) -> some View {
        let selectedTYV = subscriptionTYV.selectedPlanTYV == planTYV
        return Button {
            withAnimation(.easeInOut(duration: 0.18)) { subscriptionTYV.selectedPlanTYV = planTYV }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(planTYV.titleTYV)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.tyvTextPrimary)
                    Spacer()
                    TYVCheckbox(selectedTYV: selectedTYV)
                }
                Text(subscriptionTYV.priceTYV(forTYV: planTYV) + " / " + planTYV.periodTYV)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Color.tyvTextPrimary)
                Text(planTYV.subtitleTYV)
                    .font(.system(size: 10))
                    .foregroundStyle(Color.tyvTextSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, compactTYV ? 8 : 10)
            .frame(maxWidth: .infinity, minHeight: compactTYV ? 64 : 76, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 12).fill(selectedTYV ? Color.tyvSelectionBackground : Color.tyvCellBackground))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(selectedTYV ? Color.tyvPrimary : Color.tyvBorder, lineWidth: selectedTYV ? 2 : 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func purchaseAreaTYV(compactTYV: Bool) -> some View {
        VStack(spacing: 8) {
            if subscriptionTYV.trialEligibleTYV {
                Toggle(isOn: $subscriptionTYV.trialEnabledTYV) {
                    Text("开启 3 天免费试用，到期后 \(subscriptionTYV.priceTYV(forTYV: subscriptionTYV.selectedPlanTYV)) / \(subscriptionTYV.selectedPlanTYV.periodTYV)")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.tyvTextSecondary)
                }
                .toggleStyle(SwitchToggleStyle(tint: Color.tyvPrimary))
            }
            Button {
                Task { @MainActor in
                    let successTYV = await subscriptionTYV.purchaseTYV(planTYV: subscriptionTYV.selectedPlanTYV)
                    if successTYV || !subscriptionTYV.isPremiumTYV {
                        if successTYV {
                            purchaseCompletedTYV(true)
                        } else if let messageTYV = subscriptionTYV.messageTYV {
                            restoredMessageTYV = messageTYV
                        }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    if subscriptionTYV.isPurchasingTYV { ProgressView().tint(.white) }
                    Text(subscriptionTYV.isPurchasingTYV ? "正在处理..." :
                            (subscriptionTYV.trialEnabledTYV && subscriptionTYV.trialEligibleTYV ? "开始免费试用" : "继续"))
                    Text(subscriptionTYV.priceTYV(forTYV: subscriptionTYV.selectedPlanTYV))
                        .font(.system(size: 13, weight: .medium))
                        .opacity(0.85)
                }
                .frame(maxWidth: .infinity)
                .frame(height: compactTYV ? 46 : 50)
            }
            .buttonStyle(TYVPrimaryButtonStyle())
            .disabled(subscriptionTYV.isPurchasingTYV)
            .accessibilityIdentifier("tyv.paywall.continue")

            HStack {
                Button("恢复购买") {
                    Task { @MainActor in
                        let restoredTYV = await subscriptionTYV.restoreTYV()
                        if restoredTYV { purchaseCompletedTYV(true) } else { restoredMessageTYV = subscriptionTYV.messageTYV }
                    }
                }
                .font(.system(size: 12))
                .foregroundStyle(Color.tyvTextSecondary)
                Spacer()
                Button("关闭") {
                    if isOnboardingTYV {
                        skipActionTYV?()
                    } else {
                        closeActionTYV()
                    }
                }
                .font(.system(size: 12))
                .foregroundStyle(Color.tyvTextSecondary)
                if let skipActionTYV, isOnboardingTYV {
                    Spacer()
                    Button("以后再说") { skipActionTYV() }
                        .font(.system(size: 12))
                        .foregroundStyle(Color.tyvPrimary)
                }
            }
            .padding(.horizontal, 4)
        }
    }

    private var footerTYV: some View {
        VStack(spacing: 4) {
            Text("订阅后自动续期，可随时在系统设置中取消。")
                .font(.system(size: 10))
                .foregroundStyle(Color.tyvTextSecondary)
                .frame(maxWidth: .infinity)
            HStack(spacing: 12) {
                Button("服务条款") { termsShownTYV = true }
                Button("隐私政策") { privacyShownTYV = true }
                Button("订阅说明") { termsShownTYV = true }
            }
            .font(.system(size: 10))
            .foregroundStyle(Color.tyvTextSecondary)
        }
    }
}
