// Architecture: FunctionalCoreShell
// Layer: Presentation
import SwiftUI
import AVFoundation
import MessageUI
import UIKit

struct QRHistoryTYVEntry: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var nameTYV: String
    var dateTYV: Date
}

final class QRHistoryTYVStore: @unchecked Sendable {
    static let shared = QRHistoryTYVStore()
    private let urlTYV = TYVLocations.qrHistoryURL

    func loadTYV() -> [QRHistoryTYVEntry] {
        guard let dataTYV = try? Data(contentsOf: urlTYV),
              let entriesTYV = try? JSONDecoder.tyvDecoder.decode([QRHistoryTYVEntry].self, from: dataTYV) else { return [] }
        return entriesTYV.sorted { $0.dateTYV > $1.dateTYV }
    }

    func appendTYV(_ contentTYV: String) {
        var entriesTYV = loadTYV()
        entriesTYV.insert(QRHistoryTYVEntry(nameTYV: contentTYV, dateTYV: Date()), at: 0)
        if entriesTYV.count > 100 { entriesTYV = Array(entriesTYV.prefix(100)) }
        if let dataTYV = try? JSONEncoder.tyvEncoder.encode(entriesTYV) {
            try? dataTYV.write(to: urlTYV, options: .atomic)
        }
    }

    func deleteTYV(_ idsTYV: Set<UUID>) {
        var entriesTYV = loadTYV()
        entriesTYV.removeAll { idsTYV.contains($0.id) }
        if let dataTYV = try? JSONEncoder.tyvEncoder.encode(entriesTYV) {
            try? dataTYV.write(to: urlTYV, options: .atomic)
        }
    }
}

final class QRScannerControllerTYV: NSObject, ObservableObject, @unchecked Sendable {
    let sessionTYV = AVCaptureSession()
    @Published var isReadyTYV = false
    @Published var permissionDeniedTYV = false
    @Published var lastCodeTYV: String?
    private let sessionQueueTYV = DispatchQueue(label: "tyv.qr.session")
    private var isConfiguredTYV = false

    func configureTYV() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            startTYV()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] grantedTYV in
                DispatchQueue.main.async {
                    if grantedTYV { self?.startTYV() } else { self?.permissionDeniedTYV = true }
                }
            }
        default:
            permissionDeniedTYV = true
        }
    }

    private func startTYV() {
        sessionQueueTYV.async { [weak self] in
            guard let self else { return }
            if !self.isConfiguredTYV { self.configureSessionTYV() }
            if !self.sessionTYV.isRunning { self.sessionTYV.startRunning() }
            DispatchQueue.main.async { self.isReadyTYV = true }
        }
    }

    private func configureSessionTYV() {
        sessionTYV.beginConfiguration()
        defer { sessionTYV.commitConfiguration(); isConfiguredTYV = true }
        guard let deviceTYV = AVCaptureDevice.default(for: .video),
              let inputTYV = try? AVCaptureDeviceInput(device: deviceTYV),
              sessionTYV.canAddInput(inputTYV) else {
            DispatchQueue.main.async { self.permissionDeniedTYV = true }
            return
        }
        sessionTYV.addInput(inputTYV)
        let outputTYV = AVCaptureMetadataOutput()
        guard sessionTYV.canAddOutput(outputTYV) else { return }
        sessionTYV.addOutput(outputTYV)
        outputTYV.setMetadataObjectsDelegate(self, queue: .main)
        outputTYV.metadataObjectTypes = [.qr, .ean13, .ean8, .code128, .code39, .code93, .upce, .pdf417, .aztec, .dataMatrix]
    }

    func stopTYV() {
        sessionQueueTYV.async { [weak self] in
            if self?.sessionTYV.isRunning == true { self?.sessionTYV.stopRunning() }
        }
    }
}

extension QRScannerControllerTYV: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        guard lastCodeTYV == nil else { return }
        if let objectTYV = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
           let valueTYV = objectTYV.stringValue, !valueTYV.isEmpty {
            lastCodeTYV = valueTYV
            QRHistoryTYVStore.shared.appendTYV(valueTYV)
        }
    }
}

struct QRScannerTYVView: View {
    let onCloseTYV: () -> Void
    @StateObject private var scannerTYV = QRScannerControllerTYV()
    @State private var showHistoryTYV = false
    @State private var scannedCodeTYV: String?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if let scannedCodeTYV {
                QRResultTYVView(contentTYV: scannedCodeTYV, onCloseTYV: onCloseTYV, onHistoryTYV: { showHistoryTYV = true })
            } else if scannerTYV.permissionDeniedTYV {
                QRPermissionTYVView(onCloseTYV: onCloseTYV, onHistoryTYV: { showHistoryTYV = true })
            } else {
                CameraPreviewTYV(sessionTYV: scannerTYV.sessionTYV)
                    .ignoresSafeArea()
                VStack {
                    HStack {
                        Button { onCloseTYV() } label: {
                            Image(systemName: "xmark").foregroundStyle(.white).font(.system(size: 17, weight: .semibold))
                                .frame(width: 38, height: 38)
                                .background(Circle().fill(Color.black.opacity(0.4)))
                        }
                        .buttonStyle(.plain)
                        Spacer()
                        Button { showHistoryTYV = true } label: {
                            Image(systemName: "clock.arrow.circlepath").foregroundStyle(.white).font(.system(size: 17))
                                .frame(width: 38, height: 38)
                                .background(Circle().fill(Color.black.opacity(0.4)))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 18).padding(.top, 10)
                    Spacer()
                    ZStack {
                        RoundedRectangle(cornerRadius: 20).stroke(Color.tyvPrimary, lineWidth: 3).frame(width: 240, height: 240)
                        Image(systemName: "qrcode.viewfinder").font(.system(size: 48, weight: .light)).foregroundStyle(.white.opacity(0.5))
                    }
                    Text("将二维码 / 条码放入框内").font(.system(size: 12)).foregroundStyle(.white.opacity(0.8)).padding(.top, 14)
                    Spacer()
                }
            }
        }
        .onAppear { scannerTYV.configureTYV() }
        .onDisappear { scannerTYV.stopTYV() }
        .onChange(of: scannerTYV.lastCodeTYV) { newValueTYV in
            if let newValueTYV { scannedCodeTYV = newValueTYV }
        }
        .sheet(isPresented: $showHistoryTYV) {
            QRHistoryTYVView()
        }
    }
}

struct QRPermissionTYVView: View {
    let onCloseTYV: () -> Void
    let onHistoryTYV: () -> Void
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "camera.viewfinder").font(.system(size: 56, weight: .light)).foregroundStyle(Color.tyvPrimary)
            Text("开启相机权限").font(.system(size: 22, weight: .bold)).foregroundStyle(.white)
            Text("扫描二维码需要相机权限，请在系统设置中允许访问相机。").font(.system(size: 13)).foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
            Button("去设置") {
                if let urlTYV = URL(string: UIApplication.openSettingsURLString), UIApplication.shared.canOpenURL(urlTYV) {
                    UIApplication.shared.open(urlTYV)
                }
            }
            .buttonStyle(TYVPrimaryButtonStyle())
            .padding(.horizontal, 50)
            Button("查看扫码历史") { onHistoryTYV() }
                .font(.system(size: 13)).foregroundStyle(Color.tyvPrimary)
            Button("关闭") { onCloseTYV() }
                .font(.system(size: 13)).foregroundStyle(.white.opacity(0.6))
        }
        .padding(24)
    }
}

struct QRResultTYVView: View {
    let contentTYV: String
    let onCloseTYV: () -> Void
    var onHistoryTYV: (() -> Void)? = nil
    @State private var showShareTYV = false
    @State private var messageTYV: String?
    @State private var showMessageTYV = false
    @State private var showMailTYV = false
    @State private var showMessageComposeTYV = false

    private enum KindTYV { case url, sms, email, text }

    private var kindTYV: KindTYV {
        let lowerTYV = contentTYV.lowercased()
        if lowerTYV.hasPrefix("http://") || lowerTYV.hasPrefix("https://") || lowerTYV.hasPrefix("www.") { return .url }
        if lowerTYV.hasPrefix("sms:") || lowerTYV.hasPrefix("tel:") { return .sms }
        if lowerTYV.hasPrefix("mailto:") { return .email }
        if contentTYV.contains("@") && contentTYV.contains(".") { return .email }
        return .text
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    switch kindTYV {
                    case .url:
                        containerTYV(titleTYV: "链接") {
                            Text(contentTYV).font(.system(size: 13)).foregroundStyle(Color.tyvPrimary).textSelection(.enabled)
                        }
                    case .sms:
                        containerTYV(titleTYV: "短信") {
                            Text(contentTYV.replacingOccurrences(of: "sms:", with: "").replacingOccurrences(of: "tel:", with: ""))
                                .font(.system(size: 13)).foregroundStyle(Color.tyvTextPrimary)
                        }
                    case .email:
                        containerTYV(titleTYV: "邮件") {
                            Text(contentTYV.replacingOccurrences(of: "mailto:", with: ""))
                                .font(.system(size: 13)).foregroundStyle(Color.tyvTextPrimary)
                        }
                    case .text:
                        containerTYV(titleTYV: "内容") {
                            Text(contentTYV).font(.system(size: 13)).foregroundStyle(Color.tyvTextPrimary).textSelection(.enabled)
                        }
                    }
                    HStack(spacing: 12) {
                        Button("打开链接") { openURLTYV() }
                            .buttonStyle(TYVPrimaryButtonStyle())
                        Button("复制") { copyTYV() }
                            .buttonStyle(TYVPrimaryButtonStyle(filledTYV: false))
                    }
                    HStack(spacing: 16) {
                        actionButtonTYV("分享", "square.and.arrow.up") { showShareTYV = true }
                        actionButtonTYV("短信", "message") { composeSMSComposeTYV() }
                        actionButtonTYV("邮件", "envelope") { composeMailTYV() }
                        if let onHistoryTYV {
                            actionButtonTYV("历史", "clock.arrow.circlepath") { onHistoryTYV() }
                        }
                    }
                    if let messageTYV {
                        Text(messageTYV).font(.system(size: 12)).foregroundStyle(Color.tyvTextSecondary)
                    }
                }
                .padding(16)
            }
            .background(Color.tyvMainBackground.ignoresSafeArea())
            .navigationTitle("扫描结果")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("返回") { onCloseTYV() } }
            }
        }
        .sheet(isPresented: $showShareTYV) { ShareSheetTYV(itemsTYV: [contentTYV]) }
        .sheet(isPresented: $showMailTYV) { MailComposeTYV(recipientTYV: mailRecipientTYV, subjectTYV: "来自 PDF扫描 的分享") }
        .sheet(isPresented: $showMessageComposeTYV) { MessageComposeTYV(recipientTYV: smsRecipientTYV, bodyTYV: contentTYV) }
        .alert("提示", isPresented: $showMessageTYV) { Button("好", role: .cancel) {} } message: { Text(messageTYV ?? "") }
    }

    private var mailRecipientTYV: String {
        contentTYV.replacingOccurrences(of: "mailto:", with: "").components(separatedBy: "?").first ?? ""
    }
    private var smsRecipientTYV: String {
        contentTYV.replacingOccurrences(of: "sms:", with: "").replacingOccurrences(of: "tel:", with: "").components(separatedBy: "?").first ?? ""
    }

    private func containerTYV<Content: View>(titleTYV: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titleTYV).font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.tyvTextSecondary)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .tyvCard(strokeTYV: false)
    }

    private func actionButtonTYV(_ titleTYV: String, _ iconTYV: String, actionTYV: @escaping () -> Void) -> some View {
        Button(action: actionTYV) {
            VStack(spacing: 5) {
                Image(systemName: iconTYV).font(.system(size: 19)).foregroundStyle(Color.tyvPrimary)
                Text(titleTYV).font(.system(size: 10)).foregroundStyle(Color.tyvTextPrimary)
            }
            .frame(maxWidth: .infinity).frame(height: 54)
            .background(RoundedRectangle(cornerRadius: 10).fill(Color.tyvCellBackground))
        }
        .buttonStyle(.plain)
    }

    private func openURLTYV() {
        var candidateTYV = contentTYV
        if !candidateTYV.lowercased().hasPrefix("http") {
            if candidateTYV.lowercased().hasPrefix("www.") { candidateTYV = "https://\(candidateTYV)" }
        }
        guard let urlTYV = URL(string: candidateTYV), UIApplication.shared.canOpenURL(urlTYV) else {
            messageTYV = "无法打开该链接"
            showMessageTYV = true
            return
        }
        UIApplication.shared.open(urlTYV)
    }

    private func copyTYV() {
        UIPasteboard.general.string = contentTYV
        messageTYV = "已复制到剪贴板"
        showMessageTYV = true
    }

    private func composeSMSComposeTYV() {
        if MFMessageComposeViewController.canSendText() {
            showMessageComposeTYV = true
        } else {
            messageTYV = "当前设备无法发送短信"
            showMessageTYV = true
        }
    }

    private func composeMailTYV() {
        if MFMailComposeViewController.canSendMail() {
            showMailTYV = true
        } else {
            messageTYV = "当前设备未配置邮件账户"
            showMessageTYV = true
        }
    }
}

struct MailComposeTYV: UIViewControllerRepresentable {
    let recipientTYV: String
    let subjectTYV: String
    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let controllerTYV = MFMailComposeViewController()
        controllerTYV.setToRecipients([recipientTYV])
        controllerTYV.setSubject(subjectTYV)
        return controllerTYV
    }
    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) {}
}

struct MessageComposeTYV: UIViewControllerRepresentable {
    let recipientTYV: String
    let bodyTYV: String
    func makeUIViewController(context: Context) -> MFMessageComposeViewController {
        let controllerTYV = MFMessageComposeViewController()
        if !recipientTYV.isEmpty { controllerTYV.recipients = [recipientTYV] }
        controllerTYV.body = bodyTYV
        return controllerTYV
    }
    func updateUIViewController(_ uiViewController: MFMessageComposeViewController, context: Context) {}
}

struct QRHistoryTYVView: View {
    @Environment(\.dismiss) private var dismissTYV
    @State private var entriesTYV = QRHistoryTYVStore.shared.loadTYV()
    @State private var selectedEntryTYV: QRHistoryTYVEntry?

    var body: some View {
        NavigationStack {
            Group {
                if entriesTYV.isEmpty {
                    TYVEmptyView(iconTYV: "qrcode", titleTYV: "暂无扫码记录", subtitleTYV: "扫描二维码或条码后会自动记录")
                } else {
                    List {
                        ForEach(entriesTYV) { entryTYV in
                            Button {
                                selectedEntryTYV = entryTYV
                            } label: {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(entryTYV.nameTYV).font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(Color.tyvTextPrimary).lineLimit(1)
                                    Text(entryTYV.dateTYV.formatted(date: .abbreviated, time: .shortened))
                                        .font(.system(size: 10)).foregroundStyle(Color.tyvTextSecondary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete { offsetsTYV in
                            let idsTYV = Set(offsetsTYV.map { entriesTYV[$0].id })
                            QRHistoryTYVStore.shared.deleteTYV(idsTYV)
                            entriesTYV = QRHistoryTYVStore.shared.loadTYV()
                        }
                    }
                }
            }
            .navigationTitle("扫码历史")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("关闭") { dismissTYV() } } }
        }
        .sheet(item: $selectedEntryTYV) { entryTYV in
            QRResultTYVView(contentTYV: entryTYV.nameTYV, onCloseTYV: { selectedEntryTYV = nil })
        }
    }
}
