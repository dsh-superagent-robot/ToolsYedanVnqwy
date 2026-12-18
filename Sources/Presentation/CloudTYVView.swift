// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI

struct CloudTYVView: View {
    @EnvironmentObject private var modelTYV: AppTYVModel
    @EnvironmentObject private var subscriptionTYV: SubscriptionTYVModel
    @EnvironmentObject private var actionsTYV: AppTYVActions
    @Environment(\.dismiss) private var dismissTYV

    @State private var tabTYV = 0
    @State private var iCloudAvailableTYV = FileManager.default.ubiquityIdentityToken != nil
    @State private var isSyncingTYV = false
    @State private var messageTYV: String?
    @State private var showMessageTYV = false
    @State private var showUpgradeTYV = false
    @State private var backupProgressTYV = 0.0

    private var documentsTYV: [RecordTYVDocument] {
        modelTYV.snapshotTYV.storedTYVRecords.filter { !$0.isFolder }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    topBarTYV
                    Picker("", selection: $tabTYV) {
                        Text("云端").tag(0)
                        Text("网盘").tag(1)
                        Text("同步").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: tabTYV) { _ in }
                    iCloudRowTYV
                    backupBarTYV
                    if isSyncingTYV {
                        ProgressView(value: backupProgressTYV) {
                            Text("正在备份到 iCloud...").font(.system(size: 12))
                        }
                        .tint(Color.tyvPrimary)
                    }
                    if let messageTYV {
                        Text(messageTYV).font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                    }
                    Text("云备份属于高级会员权益。备份内容为你选择的文档 PDF，保存到系统 iCloud 云盘；未连接 iCloud 时会给出系统设置引导。")
                        .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
                }
                .padding(16)
            }
            .background(Color.tyvMainBackground.ignoresSafeArea())
            .navigationTitle("云备份")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismissTYV() } } }
        }
        .alert("提示", isPresented: $showMessageTYV) { Button("好", role: .cancel) {} } message: { Text(messageTYV ?? "") }
        .alert("云备份是高级会员功能", isPresented: $showUpgradeTYV) {
            Button("以后再说", role: .cancel) {}
            Button("升级") {
                dismissTYV()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    actionsTYV.openPaywallTYV(sourceTYV: "limit")
                }
            }
        } message: {
            Text("升级高级版后可使用 iCloud 备份。")
        }
    }

    private var topBarTYV: some View {
        HStack {
            Button { dismissTYV() } label: {
                Image(systemName: "chevron.left").font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.tyvTextPrimary)
            }
            .buttonStyle(.plain)
            Spacer()
        }
    }

    private var iCloudRowTYV: some View {
        HStack(spacing: 12) {
            Image(systemName: "icloud.fill")
                .font(.system(size: 24)).foregroundStyle(Color.tyvPrimary)
                .frame(width: 44, height: 44)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.tyvPrimary.opacity(0.1)))
            VStack(alignment: .leading, spacing: 3) {
                Text("iCloud 云盘").font(.system(size: 15, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                Text(iCloudAvailableTYV ? "已连接，可备份文档" : "请先连接 iCloud")
                    .font(.system(size: 11)).foregroundStyle(Color.tyvTextSecondary)
            }
            Spacer()
            if isSyncingTYV {
                ProgressView()
            } else {
                Button(iCloudAvailableTYV ? "同步" : "连接") {
                    if !iCloudAvailableTYV {
                        messageTYV = "请先在系统设置中连接 iCloud"
                        showMessageTYV = true
                        if let urlTYV = URL(string: UIApplication.openSettingsURLString), UIApplication.shared.canOpenURL(urlTYV) {
                            // 提供跳转入口，但不强制打开。
                            _ = urlTYV
                        }
                    } else {
                        startBackupTYV()
                    }
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.tyvPrimary)
            }
        }
        .padding(14)
        .tyvCard(strokeTYV: false)
    }

    private var backupBarTYV: some View {
        Button {
            startBackupTYV()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "icloud.and.arrow.up").foregroundStyle(Color.tyvPrimary)
                VStack(alignment: .leading, spacing: 2) {
                    Text("剩余 \(PreferencesTYV.freeScansLeftTYV) 次免费扫描")
                        .font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.tyvTextPrimary)
                    Text("免费试用高级备份与无限扫描").font(.system(size: 10)).foregroundStyle(Color.tyvTextSecondary)
                }
                Spacer()
                Text("立即试用").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.tyvPrimary)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color.tyvTagBackground))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func startBackupTYV() {
        guard !isSyncingTYV else { return }
        guard subscriptionTYV.isPremiumTYV else {
            showUpgradeTYV = true
            return
        }
        iCloudAvailableTYV = FileManager.default.ubiquityIdentityToken != nil
        guard iCloudAvailableTYV else {
            messageTYV = "iCloud 账号未连接，请前往系统设置连接账号"
            showMessageTYV = true
            return
        }
        guard let containerTYV = FileManager.default.url(forUbiquityContainerIdentifier: nil) else {
            messageTYV = "请先在系统设置中连接 iCloud"
            showMessageTYV = true
            return
        }
        isSyncingTYV = true
        backupProgressTYV = 0
        Task {
            let targetTYV = containerTYV.appendingPathComponent("Documents/PDF扫描", isDirectory: true)
            try? FileManager.default.createDirectory(at: targetTYV, withIntermediateDirectories: true)
            let docsTYV = documentsTYV
            for (indexTYV, documentTYV) in docsTYV.enumerated() {
                if let dataTYV = ImageTYVRenderer.makePDFTYV(pagesTYV: documentTYV.pages, optionsTYV: PDFTYVOptions(paperNameTYV: PreferencesTYV.paperNameTYV, includePageNumbersTYV: false)) {
                    let safeNameTYV = documentTYV.name.replacingOccurrences(of: "/", with: "-")
                    try? dataTYV.write(to: targetTYV.appendingPathComponent("\(safeNameTYV).pdf"), options: .atomic)
                    var updatedTYV = documentTYV
                    updatedTYV.iCloudBackup = true
                    _ = await modelTYV.applyTYV(.saveTYVRecord(updatedTYV))
                }
                await MainActor.run {
                    backupProgressTYV = Double(indexTYV + 1) / Double(max(docsTYV.count, 1))
                }
            }
            await MainActor.run {
                isSyncingTYV = false
                messageTYV = "iCloud 备份完成"
            }
        }
    }
}
