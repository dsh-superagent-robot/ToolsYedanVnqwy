// Architecture: FunctionalCoreShell
// Layer: Presentation / Camera
import SwiftUI
import AVFoundation
import Vision
import UIKit

final class CameraTYVController: NSObject, ObservableObject, @unchecked Sendable {
    @Published var isReadyTYV = false
    @Published var permissionDeniedTYV = false
    @Published var errorMessageTYV: String?
    @Published var flashOnTYV = false
    @Published var usingFrontTYV = false
    @Published var capturedImageTYV: UIImage?
    @Published var autoCaptureEnabledTYV = PreferencesTYV.autoScanEnabledTYV

    let sessionTYV = AVCaptureSession()
    private let photoOutputTYV = AVCapturePhotoOutput()
    private let videoOutputTYV = AVCaptureVideoDataOutput()
    private let sessionQueueTYV = DispatchQueue(label: "tyv.camera.session")
    private let videoQueueTYV = DispatchQueue(label: "tyv.camera.video")
    private var currentInputTYV: AVCaptureDeviceInput?
    private var isConfiguredTYV = false
    private var isCapturingTYV = false
    private var lastAutoCaptureTYV = Date.distantPast
    private var stableFramesTYV = 0
    private var onAutoCaptureTYV: (() -> Void)?
    private let autoFlagLockTYV = NSLock()
    private let inputLockTYV = NSLock()
    private var autoCaptureFlagTYV = PreferencesTYV.autoScanEnabledTYV

    func configureTYV() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            startSessionTYV()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] grantedTYV in
                DispatchQueue.main.async {
                    guard let self else { return }
                    if grantedTYV { self.startSessionTYV() } else { self.permissionDeniedTYV = true }
                }
            }
        default:
            permissionDeniedTYV = true
        }
    }

    private func startSessionTYV() {
        sessionQueueTYV.async { [weak self] in
            guard let self else { return }
            if !self.isConfiguredTYV { self.configureSessionTYV() }
            if !self.sessionTYV.isRunning { self.sessionTYV.startRunning() }
            DispatchQueue.main.async { self.isReadyTYV = true }
        }
    }

    private func configureSessionTYV() {
        sessionTYV.beginConfiguration()
        sessionTYV.sessionPreset = .photo
        defer { sessionTYV.commitConfiguration(); isConfiguredTYV = true }

        guard let deviceTYV = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let inputTYV = try? AVCaptureDeviceInput(device: deviceTYV),
              sessionTYV.canAddInput(inputTYV) else {
            DispatchQueue.main.async { self.permissionDeniedTYV = true }
            return
        }
        sessionTYV.addInput(inputTYV)
        setCurrentInputTYV(inputTYV)
        if sessionTYV.canAddOutput(photoOutputTYV) {
            sessionTYV.addOutput(photoOutputTYV)
        }
        videoOutputTYV.alwaysDiscardsLateVideoFrames = true
        videoOutputTYV.setSampleBufferDelegate(self, queue: videoQueueTYV)
        if sessionTYV.canAddOutput(videoOutputTYV) {
            sessionTYV.addOutput(videoOutputTYV)
        }
    }

    func stopSessionTYV() {
        sessionQueueTYV.async { [weak self] in
            guard let self else { return }
            if self.sessionTYV.isRunning { self.sessionTYV.stopRunning() }
        }
    }

    func setAutoCaptureTYV(_ enabledTYV: Bool, actionTYV: @escaping () -> Void) {
        autoCaptureEnabledTYV = enabledTYV
        autoFlagLockTYV.lock()
        autoCaptureFlagTYV = enabledTYV
        autoFlagLockTYV.unlock()
        PreferencesTYV.autoScanEnabledTYV = enabledTYV
        onAutoCaptureTYV = actionTYV
    }

    private func isAutoCaptureEnabledTYV() -> Bool {
        autoFlagLockTYV.lock()
        defer { autoFlagLockTYV.unlock() }
        return autoCaptureFlagTYV
    }

    func handleTapTYV() {
        guard isReadyTYV, !isCapturingTYV else { return }
        isCapturingTYV = true
        let settingsTYV = AVCapturePhotoSettings()
        if let deviceTYV = getCurrentInputTYV()?.device, deviceTYV.hasFlash, deviceTYV.hasTorch {
            settingsTYV.flashMode = flashOnTYV ? .on : .off
        }
        photoOutputTYV.capturePhoto(with: settingsTYV, delegate: self)
    }

    private func setCurrentInputTYV(_ inputTYV: AVCaptureDeviceInput?) {
        inputLockTYV.lock()
        currentInputTYV = inputTYV
        inputLockTYV.unlock()
    }

    private func getCurrentInputTYV() -> AVCaptureDeviceInput? {
        inputLockTYV.lock()
        defer { inputLockTYV.unlock() }
        return currentInputTYV
    }

    func toggleFlashTYV() {
        guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else { return }
        flashOnTYV.toggle()
        if let deviceTYV = getCurrentInputTYV()?.device, deviceTYV.hasTorch {
            do {
                try deviceTYV.lockForConfiguration()
                deviceTYV.torchMode = flashOnTYV ? .on : .off
                deviceTYV.unlockForConfiguration()
            } catch {
                flashOnTYV = false
            }
        }
    }

    func switchCameraTYV() {
        sessionQueueTYV.async { [weak self] in
            guard let self else { return }
            guard let currentTYV = self.getCurrentInputTYV() else { return }
            let newPositionTYV: AVCaptureDevice.Position = currentTYV.device.position == .back ? .front : .back
            guard let newDeviceTYV = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: newPositionTYV),
                  let newInputTYV = try? AVCaptureDeviceInput(device: newDeviceTYV) else { return }
            self.sessionTYV.beginConfiguration()
            self.sessionTYV.removeInput(currentTYV)
            if self.sessionTYV.canAddInput(newInputTYV) {
                self.sessionTYV.addInput(newInputTYV)
                self.setCurrentInputTYV(newInputTYV)
            } else {
                self.sessionTYV.addInput(currentTYV)
            }
            self.sessionTYV.commitConfiguration()
            DispatchQueue.main.async { self.usingFrontTYV = newPositionTYV == .front }
        }
    }

    private func processPhotoTYV(_ dataTYV: Data?) {
        isCapturingTYV = false
        guard let dataTYV, let imageTYV = UIImage(data: dataTYV) else {
            DispatchQueue.main.async { self.errorMessageTYV = "拍摄失败，请重试" }
            return
        }
        DispatchQueue.main.async {
            self.capturedImageTYV = imageTYV
        }
    }
}

extension CameraTYVController: AVCapturePhotoCaptureDelegate {
    nonisolated func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let dataTYV = photo.fileDataRepresentation()
        Task { @MainActor in
            self.processPhotoTYV(dataTYV)
            if let error {
                self.errorMessageTYV = "拍摄失败：\(error.localizedDescription)"
            }
        }
    }
}

extension CameraTYVController: AVCaptureVideoDataOutputSampleBufferDelegate {
    nonisolated func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard isAutoCaptureEnabledTYV(), Date().timeIntervalSince(lastAutoCaptureTYV) > 2.2 else { return }
        guard let pixelBufferTYV = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let requestTYV = VNDetectRectanglesRequest { [weak self] requestTYV, _ in
            guard let self else { return }
            let observationTYV = (requestTYV.results as? [VNRectangleObservation])?.max(by: {
                $0.boundingBox.width * $0.boundingBox.height < $1.boundingBox.width * $1.boundingBox.height
            })
            let areaTYV = (observationTYV?.boundingBox.width ?? 0) * (observationTYV?.boundingBox.height ?? 0)
            if areaTYV > 0.3 {
                self.stableFramesTYV += 1
            } else {
                self.stableFramesTYV = 0
            }
            if self.stableFramesTYV >= 4, Date().timeIntervalSince(self.lastAutoCaptureTYV) > 2.2 {
                self.stableFramesTYV = 0
                self.lastAutoCaptureTYV = Date()
                DispatchQueue.main.async {
                    if self.isAutoCaptureEnabledTYV() { self.handleTapTYV() }
                }
            }
        }
        requestTYV.maximumObservations = 6
        requestTYV.minimumSize = 0.2
        requestTYV.minimumConfidence = 0.7
        let handlerTYV = VNImageRequestHandler(cvPixelBuffer: pixelBufferTYV, orientation: .right, options: [:])
        try? handlerTYV.perform([requestTYV])
    }
}

struct CameraPreviewTYV: UIViewRepresentable {
    let sessionTYV: AVCaptureSession

    func makeUIView(context: Context) -> PreviewUIViewTYV {
        let viewTYV = PreviewUIViewTYV()
        viewTYV.videoPreviewLayer.session = sessionTYV
        viewTYV.videoPreviewLayer.videoGravity = .resizeAspectFill
        return viewTYV
    }

    func updateUIView(_ uiView: PreviewUIViewTYV, context: Context) {
        if uiView.videoPreviewLayer.session !== sessionTYV {
            uiView.videoPreviewLayer.session = sessionTYV
        }
    }

    final class PreviewUIViewTYV: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var videoPreviewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
    }
}

struct ScannerTYVView: View {
    let modeTYV: ScannerTYVMode
    let onCompleteTYV: ([UIImage]) -> Void
    let onCancelTYV: () -> Void
    @StateObject private var cameraTYV = CameraTYVController()
    @State private var capturedTYV: [UIImage] = []
    @State private var showExitConfirmTYV = false
    @State private var showModePickerTYV = false
    @State private var showAutoNoticeTYV = false
    @State private var currentModeTYV: ScannerTYVMode
    @State private var showPermissionGuideTYV = false
    @State private var processingTYV = false
    @State private var gridVisibleTYV = true

    init(modeTYV: ScannerTYVMode, onCompleteTYV: @escaping ([UIImage]) -> Void, onCancelTYV: @escaping () -> Void) {
        self.modeTYV = modeTYV
        self.onCompleteTYV = onCompleteTYV
        self.onCancelTYV = onCancelTYV
        _currentModeTYV = State(initialValue: modeTYV)
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if cameraTYV.permissionDeniedTYV {
                CameraPermissionTYVView(isDeniedTYV: true) {
                    onCancelTYV()
                }
            } else if let capturedTYV = cameraTYV.capturedImageTYV {
                capturedPreviewTYV(capturedTYV)
            } else {
                cameraContentTYV
            }
            if processingTYV {
                TYVBusyOverlay(titleTYV: "正在处理页面...", subtitleTYV: "即将完成")
            }
        }
        .onAppear {
            cameraTYV.configureTYV()
            cameraTYV.setAutoCaptureTYV(PreferencesTYV.autoScanEnabledTYV) {
                // 自动捕获回调由控制器内部触发快门
            }
        }
        .onDisappear { cameraTYV.stopSessionTYV() }
        .onChange(of: cameraTYV.capturedImageTYV) { newValueTYV in
            guard let imageTYV = newValueTYV else { return }
            processCapturedTYV(imageTYV)
        }
        .alert("确定要退出吗？", isPresented: $showExitConfirmTYV) {
            Button("取消", role: .cancel) {}
            Button("退出", role: .destructive) { onCancelTYV() }
        } message: {
            Text("已拍摄的照片可能会丢失。" )
        }
        .alert("提示", isPresented: $showAutoNoticeTYV) {
            Button("好", role: .cancel) {}
        } message: {
            Text("未检测到清晰的文档边缘，已保留整页。")
        }
        .confirmationDialog("选择扫描模式", isPresented: $showModePickerTYV, titleVisibility: .visible) {
            ForEach(ScannerTYVMode.allCases) { mode in
                Button(mode.titleTYV) { currentModeTYV = mode }
            }
            Button("取消", role: .cancel) {}
        }
    }

    private var cameraContentTYV: some View {
        VStack(spacing: 0) {
            topBarTYV
            ZStack {
                GeometryReader { geometryTYV in
                    let frameHeightTYV = geometryTYV.size.width * 1.28
                    ZStack {
                        CameraPreviewTYV(sessionTYV: cameraTYV.sessionTYV)
                            .frame(width: geometryTYV.size.width, height: frameHeightTYV)
                            .clipped()
                        if gridVisibleTYV {
                            GridOverlayTYV().stroke(Color.white.opacity(0.35), lineWidth: 0.6)
                        }
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.tyvPrimary, lineWidth: 2)
                            .padding(24)
                        VStack {
                            Spacer()
                            if !cameraTYV.isReadyTYV {
                                ProgressView("正在启动相机").tint(.white).foregroundStyle(.white)
                                    .padding(.bottom, 30)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.top, 12)
                }
            }
            .background(Color.black)
            bottomBarTYV
        }
        .background(Color.black.ignoresSafeArea())
    }

    private var topBarTYV: some View {
        HStack(spacing: 18) {
            Button {
                if capturedTYV.isEmpty { onCancelTYV() } else { showExitConfirmTYV = true }
            } label: {
                Image(systemName: "chevron.left").font(.system(size: 19, weight: .semibold)).foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            Button {
                showModePickerTYV = true
            } label: {
                HStack(spacing: 5) {
                    Text(currentModeTYV.titleTYV).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                    Image(systemName: "chevron.down").font(.system(size: 9)).foregroundStyle(.white.opacity(0.8))
                }
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(Capsule().fill(Color.white.opacity(0.16)))
            }
            .buttonStyle(.plain)
            Spacer()
            Button { cameraTYV.toggleFlashTYV() } label: {
                Image(systemName: cameraTYV.flashOnTYV ? "bolt.fill" : "bolt.slash")
                    .foregroundStyle(cameraTYV.flashOnTYV ? Color.yellow : .white)
            }
            .buttonStyle(.plain)
            Button { gridVisibleTYV.toggle() } label: {
                Image(systemName: "grid").foregroundStyle(gridVisibleTYV ? Color.tyvPrimary : .white)
            }
            .buttonStyle(.plain)
            Button { cameraTYV.switchCameraTYV() } label: {
                Image(systemName: "arrow.triangle.2.circlepath.camera").foregroundStyle(.white)
            }
            .buttonStyle(.plain)
        }
        .font(.system(size: 18))
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(Color.black)
    }

    private var bottomBarTYV: some View {
        VStack(spacing: 14) {
            if !capturedTYV.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Array(capturedTYV.enumerated()), id: \.offset) { indexTYV, imageTYV in
                            ZStack(alignment: .topTrailing) {
                                Image(uiImage: imageTYV)
                                    .resizable().aspectRatio(contentMode: .fill)
                                    .frame(width: 52, height: 66).clipped()
                                    .cornerRadius(6)
                                Button {
                                    capturedTYV.remove(at: indexTYV)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.system(size: 13)).foregroundStyle(.white)
                                        .background(Circle().fill(Color.black.opacity(0.6)))
                                }
                                .buttonStyle(.plain)
                                .offset(x: 4, y: -4)
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                }
            }
            HStack {
                Button {
                    showAutoNoticeTYV = false
                    cameraTYV.setAutoCaptureTYV(!cameraTYV.autoCaptureEnabledTYV) {}
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: cameraTYV.autoCaptureEnabledTYV ? "viewfinder.circle.fill" : "viewfinder.circle")
                            .font(.system(size: 22))
                        Text(cameraTYV.autoCaptureEnabledTYV ? "自动" : "手动").font(.system(size: 9))
                    }
                    .foregroundStyle(cameraTYV.autoCaptureEnabledTYV ? Color.tyvPrimary : .white)
                }
                .buttonStyle(.plain)
                Spacer()
                Button {
                    cameraTYV.handleTapTYV()
                } label: {
                    ZStack {
                        Circle().stroke(Color.white, lineWidth: 4).frame(width: 74, height: 74)
                        Circle().fill(Color.white).frame(width: 60, height: 60)
                        if isCapturingTYV { ProgressView().tint(.black) }
                    }
                }
                .buttonStyle(.plain)
                .disabled(!cameraTYV.isReadyTYV)
                Spacer()
                Button {
                    finishScanTYV()
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: "checkmark.circle.fill").font(.system(size: 24))
                        Text(capturedTYV.isEmpty ? "完成" : "\(capturedTYV.count) 页")
                            .font(.system(size: 9, weight: .semibold))
                    }
                    .foregroundStyle(capturedTYV.isEmpty ? Color.white.opacity(0.4) : Color.tyvPrimary)
                }
                .buttonStyle(.plain)
                .disabled(capturedTYV.isEmpty)
            }
            .padding(.horizontal, 26)
            .padding(.bottom, 8)
            Text("将文档放入取景框内，自动识别边缘")
                .font(.system(size: 10)).foregroundStyle(.white.opacity(0.55))
                .padding(.bottom, 10)
        }
        .padding(.top, 10)
        .background(Color.black)
    }

    private var isCapturingTYV: Bool {
        cameraTYV.capturedImageTYV != nil && processingTYV
    }

    private func capturedPreviewTYV(_ imageTYV: UIImage) -> some View {
        VStack {
            HStack {
                Button {
                    cameraTYV.capturedImageTYV = nil
                } label: {
                    Image(systemName: "arrow.counterclockwise").foregroundStyle(.white)
                }
                Spacer()
                Text("页面预览").foregroundStyle(.white).font(.system(size: 14, weight: .semibold))
                Spacer()
                Button { finishScanTYV() } label: {
                    Text("完成").foregroundStyle(.white)
                }
            }
            .padding(18)
            Image(uiImage: imageTYV).resizable().aspectRatio(contentMode: .fit)
                .padding(20)
            Spacer()
        }
        .background(Color.black.ignoresSafeArea())
    }

    private func processCapturedTYV(_ imageTYV: UIImage) {
        guard !processingTYV else { return }
        processingTYV = true
        let modeTYV = currentModeTYV
        Task {
            let normalizedTYV = Self.normalizedOrientationTYV(imageTYV)
            let quadTYV = await ImageTYVRenderer.detectedQuadTYV(inTYV: normalizedTYV)
            var pageImageTYV = normalizedTYV
            if let quadTYV {
                pageImageTYV = ImageTYVRenderer.croppedImageTYV(normalizedTYV, quadTYV: quadTYV)
            }
            await MainActor.run {
                capturedTYV.append(pageImageTYV)
                cameraTYV.capturedImageTYV = nil
                processingTYV = false
                if modeTYV == .idCard || modeTYV == .passport {
                    if capturedTYV.count >= 2 { finishScanTYV() }
                }
            }
        }
    }

    private func finishScanTYV() {
        guard !capturedTYV.isEmpty else { return }
        let imagesTYV = capturedTYV
        cameraTYV.stopSessionTYV()
        onCompleteTYV(imagesTYV)
    }

    static func normalizedOrientationTYV(_ imageTYV: UIImage) -> UIImage {
        guard imageTYV.imageOrientation != .up else { return imageTYV }
        let formatTYV = UIGraphicsImageRendererFormat()
        formatTYV.scale = 1
        formatTYV.opaque = true
        return UIGraphicsImageRenderer(size: imageTYV.size, format: formatTYV).image { _ in
            imageTYV.draw(in: CGRect(origin: .zero, size: imageTYV.size))
        }
    }
}

struct GridOverlayTYV: Shape {
    func path(in rect: CGRect) -> Path {
        var pathTYV = Path()
        for fractionTYV in [0.33, 0.66] {
            pathTYV.move(to: CGPoint(x: rect.width * fractionTYV, y: 0))
            pathTYV.addLine(to: CGPoint(x: rect.width * fractionTYV, y: rect.height))
            pathTYV.move(to: CGPoint(x: 0, y: rect.height * fractionTYV))
            pathTYV.addLine(to: CGPoint(x: rect.width, y: rect.height * fractionTYV))
        }
        return pathTYV
    }
}

struct CameraPermissionTYVView: View {
    let isDeniedTYV: Bool
    let onCloseTYV: () -> Void
    @Environment(\.openURL) private var openURLTYV

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.tyvPrimary.opacity(0.16), Color.tyvPageBackground],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 18) {
                Spacer()
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 64, weight: .light))
                    .foregroundStyle(Color.tyvPrimary)
                Text(isDeniedTYV ? "开启相机权限" : "允许 PDF扫描 访问相机")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Color.tyvTextPrimary)
                    .multilineTextAlignment(.center)
                Text(isDeniedTYV ? "请在系统设置中允许访问相机后开始扫描。" : "你可以随时在设备设置中更改权限。")
                    .font(.system(size: 14))
                    .foregroundStyle(Color.tyvTextSecondary)
                    .multilineTextAlignment(.center)
                Button(isDeniedTYV ? "去设置" : "访问相机") {
                    if let urlTYV = URL(string: UIApplication.openSettingsURLString), UIApplication.shared.canOpenURL(urlTYV) {
                        UIApplication.shared.open(urlTYV)
                    }
                }
                .buttonStyle(TYVPrimaryButtonStyle())
                .padding(.horizontal, 40)
                Button("返回") { onCloseTYV() }
                    .font(.system(size: 14)).foregroundStyle(Color.tyvTextSecondary)
                Spacer()
            }
            .padding(24)
        }
    }
}
