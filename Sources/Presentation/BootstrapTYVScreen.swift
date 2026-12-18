// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI

struct BootstrapTYVScreen: View {
    @StateObject private var modelTYV: AppTYVModel
    @StateObject private var subscriptionTYV = SubscriptionTYVModel()
    @StateObject private var actionsTYV = AppTYVActions()
    @State private var showLaunchTYV = true
    @State private var bootstrapErrorTYV: String?

    init() {
        let storeTYV = RecordTYVFileStore(rootTYVURL: TYVLocations.supportDirectoryURL)
        do {
            let featureTYV = try RecordsTYVAssembly.makeTYVFeature(fileTYVURL: TYVLocations.snapshotURL)
            _modelTYV = StateObject(wrappedValue: AppTYVModel(featureTYV: featureTYV, fileStoreTYV: storeTYV))
        } catch {
            let fallbackTYV = RecordsTYVAssembly.makeTYVFeature(dataTYVRepository: FileTYVStorage(fileTYVURL: TYVLocations.snapshotURL))
            _modelTYV = StateObject(wrappedValue: AppTYVModel(featureTYV: fallbackTYV, fileStoreTYV: storeTYV))
        }
    }

    var body: some View {
        ZStack {
            if showLaunchTYV {
                LaunchTYVView()
                    .transition(.opacity)
            } else if !modelTYV.loadedTYV {
                VStack(spacing: 16) {
                    ProgressView()
                    Text("正在准备文档库").font(.system(size: 14)).foregroundStyle(Color.tyvTextSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.tyvPageBackground)
            } else if !PreferencesTYV.hasCompletedOnboardingTYV {
                OnboardingTYVView(onFinishedTYV: {
                    PreferencesTYV.hasCompletedOnboardingTYV = true
                    actionsTYV.tabTYV = .home
                })
                .environmentObject(modelTYV)
                .environmentObject(subscriptionTYV)
                .environmentObject(actionsTYV)
            } else {
                MainTYVShellView()
                    .environmentObject(modelTYV)
                    .environmentObject(subscriptionTYV)
                    .environmentObject(actionsTYV)
            }

            if modelTYV.busyTYV {
                TYVBusyOverlay(titleTYV: modelTYV.busyTitleTYV.isEmpty ? "正在准备文档..." : modelTYV.busyTitleTYV,
                               subtitleTYV: modelTYV.busySubtitleTYV)
            }

            if let toastTYV = modelTYV.toastMessageTYV {
                VStack {
                    Spacer()
                    TYVToastView(messageTYV: toastTYV)
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: showLaunchTYV)
        .animation(.easeInOut(duration: 0.2), value: modelTYV.toastMessageTYV)
        .environmentObject(modelTYV)
        .environmentObject(subscriptionTYV)
        .environmentObject(actionsTYV)
        .fullScreenCover(item: $modelTYV.paywallRequestTYV) { requestTYV in
            PaywallTYVView(sourceTYV: requestTYV.sourceTYV, requestTYV: requestTYV)
                .environmentObject(modelTYV)
                .environmentObject(subscriptionTYV)
                .environmentObject(actionsTYV)
        }
        .task {
            actionsTYV.modelTYV = modelTYV
            actionsTYV.subscriptionTYV = subscriptionTYV
            await modelTYV.loadTYV()
            try? await Task.sleep(for: .seconds(0.6))
            showLaunchTYV = false
            consumePendingURLTYV()
        }
        .onReceive(NotificationCenter.default.publisher(for: .tyvOpenURLReceived)) { _ in
            consumePendingURLTYV()
        }
    }

    private func consumePendingURLTYV() {
        guard let pendingTYV = PendingURLTYVStore.shared.consumeTYV() else { return }
        Task { @MainActor in
            await ExternalImportTYVHandler.handleTYV(urlTYV: pendingTYV.url, modelTYV: modelTYV, extractTextTYV: pendingTYV.extractText, actionsTYV: actionsTYV)
        }
    }
}

struct LaunchTYVView: View {
    @State private var scaleTYV = 0.86
    @State private var rotationTYV = 0.0

    var body: some View {
        ZStack {
            Color.tyvPrimary.ignoresSafeArea()
            VStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color.white.opacity(0.18))
                        .frame(width: 92, height: 92)
                    Image(systemName: "doc.viewfinder")
                        .font(.system(size: 42, weight: .light))
                        .foregroundStyle(.white)
                    Circle()
                        .trim(from: 0.1, to: 0.55)
                        .stroke(Color.white.opacity(0.9), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .frame(width: 112, height: 112)
                        .rotationEffect(.degrees(rotationTYV))
                }
                .scaleEffect(scaleTYV)
                Text("PDF扫描").font(.system(size: 24, weight: .bold)).foregroundStyle(.white)
                Text("扫描 · 编辑 · 导出").font(.system(size: 13)).foregroundStyle(.white.opacity(0.85))
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) { scaleTYV = 1 }
            withAnimation(.linear(duration: 1.6).repeatForever(autoreverses: false)) { rotationTYV = 360 }
        }
    }
}
