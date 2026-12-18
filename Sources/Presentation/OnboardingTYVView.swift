// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI

struct OnboardingTYVView: View {
    let onFinishedTYV: () -> Void
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @State private var pageTYV = 0
    @State private var flippingTYV = false

    var body: some View {
        ZStack {
            Color.tyvPageBackground.ignoresSafeArea()
            if pageTYV < 2 {
                featurePageTYV
            } else {
                PaywallTYVContent(
                    sourceTYV: "onboarding",
                    showsCloseTYV: false,
                    isOnboardingTYV: true,
                    closeActionTYV: {},
                    purchaseCompletedTYV: { successTYV in
                        if successTYV { onFinishedTYV() }
                    },
                    skipActionTYV: {
                        PreferencesTYV.markOnboardingSkippedTYV()
                        onFinishedTYV()
                    }
                )
                .environmentObject(subscriptionTYV)
            }
            VStack {
                HStack {
                    TYVPageDots(countTYV: 3, indexTYV: pageTYV)
                    Spacer()
                    if pageTYV < 2 {
                        Button("跳过") {
                            pageTYV = 2
                        }
                        .font(.system(size: 13))
                        .foregroundStyle(Color.tyvTextSecondary)
                    } else {
                        Button("关闭") { onFinishedTYV() }
                            .font(.system(size: 13))
                            .foregroundStyle(Color.tyvTextSecondary)
                            .accessibilityIdentifier("tyv.onboarding.close")
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 14)
                Spacer()
            }
        }
    }

    private var featurePageTYV: some View {
        VStack(spacing: 0) {
            TabView(selection: $pageTYV) {
                onboardingPageTYV(
                    tagTYV: 0,
                    titleTYV: "扫描任何纸质文档",
                    subtitleTYV: "自动检测边缘与透视校正，一次拍摄即可得到平整清晰的文档页面。",
                    accentTYV: Color.tyvPrimary,
                    illustrationTYV: AnyView(ScanIllustrationTYV())
                )
                .tag(0)
                onboardingPageTYV(
                    tagTYV: 1,
                    titleTYV: "识别文字，随时取用",
                    subtitleTYV: "OCR 识别中英文文档，复制、分享或导出为 PDF，让纸面内容真正可用。",
                    accentTYV: Color.tyvSecondary,
                    illustrationTYV: AnyView(OCRIllustrationTYV())
                )
                .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.24), value: pageTYV)

            Button {
                guard !flippingTYV else { return }
                flippingTYV = true
                withAnimation(.easeInOut(duration: 0.26)) { pageTYV = min(pageTYV + 1, 2) }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { flippingTYV = false }
            } label: {
                Text("继续")
            }
            .buttonStyle(TYVPrimaryButtonStyle())
            .padding(.horizontal, 26)
            .padding(.bottom, 8)
        }
        .padding(.top, 54)
    }

    private func onboardingPageTYV(tagTYV: Int, titleTYV: String, subtitleTYV: String, accentTYV: Color, illustrationTYV: AnyView) -> some View {
        VStack(spacing: 0) {
            illustrationTYV
                .frame(maxWidth: .infinity)
                .frame(height: 430)
                .padding(.horizontal, 22)
            VStack(spacing: 12) {
                Text(titleTYV)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(Color.tyvTextPrimary)
                    .multilineTextAlignment(.center)
                Text(subtitleTYV)
                    .font(.system(size: 14))
                    .foregroundStyle(Color.tyvTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 30)
            }
            .padding(.top, 22)
            Spacer(minLength: 10)
        }
    }
}

private struct ScanIllustrationTYV: View {
    @State private var scanOffsetTYV: CGFloat = -110
    @State private var glowTYV = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(
                    LinearGradient(colors: [Color.tyvPrimary.opacity(0.16), Color.tyvSecondary.opacity(0.05)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                )
            Circle().fill(Color.tyvPrimary.opacity(0.12)).frame(width: 210).offset(x: 100, y: -120)
            Circle().fill(Color.tyvSecondary.opacity(0.1)).frame(width: 150).offset(x: -120, y: 150)
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.12), radius: 18, y: 10)
                    .frame(width: 210, height: 280)
                VStack(alignment: .leading, spacing: 10) {
                    RoundedRectangle(cornerRadius: 4).fill(Color.tyvPrimary.opacity(0.9)).frame(width: 110, height: 14)
                    ForEach(0..<7, id: \.self) { indexTYV in
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.tyvTextPrimary.opacity(0.14))
                            .frame(width: indexTYV % 3 == 0 ? 120 : 160, height: 7)
                    }
                    Spacer()
                    HStack {
                        RoundedRectangle(cornerRadius: 4).fill(Color.tyvPrimary.opacity(0.25)).frame(width: 54, height: 34)
                        Spacer()
                    }
                }
                .padding(18)
                .frame(width: 210, height: 280)
                Rectangle()
                    .fill(
                        LinearGradient(colors: [.clear, Color.tyvPrimary, .clear], startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(height: 2.5)
                    .offset(y: scanOffsetTYV)
                    .mask(RoundedRectangle(cornerRadius: 14).frame(width: 210, height: 280))
                ForEach(0..<4, id: \.self) { cornerTYV in
                    CornerMarkerTYV()
                        .rotationEffect(.degrees(Double(cornerTYV) * 90))
                        .offset(x: cornerTYV % 2 == 0 ? -105 : 105, y: cornerTYV < 2 ? -140 : 140)
                }
            }
            .frame(width: 210, height: 280)
        }
        .frame(height: 400)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                scanOffsetTYV = 118
            }
        }
    }
}

private struct CornerMarkerTYV: View {
    var body: some View {
        Path { pathTYV in
            pathTYV.move(to: CGPoint(x: 0, y: 22))
            pathTYV.addLine(to: CGPoint(x: 0, y: 0))
            pathTYV.addLine(to: CGPoint(x: 22, y: 0))
        }
        .stroke(Color.tyvPrimary, style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
        .frame(width: 22, height: 22)
    }
}

private struct OCRIllustrationTYV: View {
    @State private var highlightTYV = 0

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(
                    LinearGradient(colors: [Color.tyvSecondary.opacity(0.18), Color.tyvPrimary.opacity(0.06)],
                                   startPoint: .topTrailing, endPoint: .bottomLeading)
                )
            Circle().fill(Color.tyvSecondary.opacity(0.12)).frame(width: 190).offset(x: -110, y: -130)
            VStack(spacing: -10) {
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
                    VStack(alignment: .leading, spacing: 9) {
                        ForEach(0..<6, id: \.self) { indexTYV in
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(indexTYV == highlightTYV ? Color.tyvPrimary.opacity(0.55) : Color.tyvTextPrimary.opacity(0.13))
                                    .frame(width: indexTYV % 2 == 0 ? 150 : 118, height: 9)
                            }
                        }
                    }
                    .padding(20)
                }
                .frame(width: 250, height: 190)
                .rotationEffect(.degrees(-5))

                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10).fill(Color.tyvPrimary.opacity(0.12)).frame(width: 46, height: 46)
                            Image(systemName: "text.viewfinder").foregroundStyle(Color.tyvPrimary).font(.system(size: 22))
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text("识别结果").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                            ForEach(0..<3, id: \.self) { indexTYV in
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color.tyvPrimary.opacity(0.22))
                                    .frame(width: CGFloat(120 - indexTYV * 18), height: 6)
                            }
                        }
                        Spacer()
                    }
                    .padding(16)
                }
                .frame(width: 280, height: 84)
                .offset(x: 12, y: 0)
            }
            .offset(y: -8)
        }
        .frame(height: 400)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                highlightTYV = 3
            }
        }
    }
}
