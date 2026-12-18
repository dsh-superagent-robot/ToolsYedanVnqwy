// Architecture: FunctionalCoreShell
// Layer: Presentation / Routing
import Foundation
import UIKit
import SwiftUI

enum MainTYVTab: String, CaseIterable {
    case home
    case tools
    case settings

    var titleTYV: String {
        switch self {
        case .home: "首页"
        case .tools: "工具"
        case .settings: "设置"
        }
    }

    var iconTYV: String {
        switch self {
        case .home: "house"
        case .tools: "square.grid.2x2"
        case .settings: "gearshape"
        }
    }
}

enum ScannerTYVMode: String, CaseIterable, Identifiable {
    case single = "SINGLE"
    case multi = "MULTI"
    case idCard = "ID CARD"
    case passport = "PASSPORT"

    var id: String { rawValue }

    var titleTYV: String {
        switch self {
        case .single: "单张"
        case .multi: "批量"
        case .idCard: "证件"
        case .passport: "护照"
        }
    }
}

enum AskAISourceTYV: String, Identifiable, CaseIterable {
    case camera, gallery, files, document

    var id: String { rawValue }

    var titleTYV: String {
        switch self {
        case .camera: "相机"
        case .gallery: "相册"
        case .files: "文件"
        case .document: "应用内文档"
        }
    }

    var iconTYV: String {
        switch self {
        case .camera: "camera"
        case .gallery: "photo.on.rectangle"
        case .files: "folder"
        case .document: "doc.text"
        }
    }
}

/// 可达的待处理外部 URL（应用代理写入，界面读取后清空）。
final class PendingURLTYVStore: @unchecked Sendable {
    static let shared = PendingURLTYVStore()
    private let lockTYV = NSLock()
    private var urlTYV: URL?
    private var extractTextTYV = false

    func storeTYV(url: URL) {
        lockTYV.lock()
        urlTYV = url
        extractTextTYV = url.absoluteString.contains("ExtractText")
        lockTYV.unlock()
    }

    func consumeTYV() -> (url: URL, extractText: Bool)? {
        lockTYV.lock()
        defer { lockTYV.unlock() }
        guard let urlTYV else { return nil }
        let resultTYV = (urlTYV, extractTextTYV)
        self.urlTYV = nil
        extractTextTYV = false
        return resultTYV
    }
}

final class TYVAppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        true
    }

    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        PendingURLTYVStore.shared.storeTYV(url: url)
        NotificationCenter.default.post(name: .tyvOpenURLReceived, object: url)
        return true
    }
}

extension Notification.Name {
    static let tyvOpenURLReceived = Notification.Name("tyv.open.url.received")
}

@MainActor
final class AppTYVActions: ObservableObject {
    @Published var tabTYV: MainTYVTab = .home
    @Published var importSheetShownTYV = false
    @Published var scannerModeTYV: ScannerTYVMode? = nil
    @Published var scannerShownTYV = false
    @Published var replaceScanPageTYV: UUID? = nil
    @Published var editorDocumentTYV: UUID? = nil
    @Published var editorStartPageTYV = 0
    @Published var editorStartOCRTYV = false
    @Published var qrScannerShownTYV = false
    @Published var qrHistoryShownTYV = false
    @Published var askAIShownTYV = false
    @Published var askAIInitialSourceTYV: AskAISourceTYV? = nil
    @Published var cloudShownTYV = false
    @Published var idSelectionShownTYV = false
    @Published var paywallOnboardingShownTYV = false
    @Published var hidesTabBarTYV = false
    @Published var photoPickerShownTYV = false
    @Published var filePickerShownTYV = false
    @Published var homeMoveSheetShownTYV = false
    @Published private(set) var gateTokenTYV = UUID()

    weak var modelTYV: AppTYVModel?
    weak var subscriptionTYV: SubscriptionTYVModel?

    func openScannerTYV(mode: ScannerTYVMode = .single) {
        if let subscriptionTYV, !subscriptionTYV.isPremiumTYV, PreferencesTYV.freeScansLeftTYV <= 0 {
            modelTYV?.requestPremiumTYV(sourceTYV: "limit_scan_daily") {
                self.scannerModeTYV = mode
                self.scannerShownTYV = true
            }
            return
        }
        scannerModeTYV = mode
        scannerShownTYV = true
    }

    func openEditorTYV(documentTYV: UUID, startPageTYV: Int = 0) {
        editorStartPageTYV = startPageTYV
        editorDocumentTYV = documentTYV
    }

    func openAskAITYV(sourceTYV: AskAISourceTYV? = nil) {
        askAIInitialSourceTYV = sourceTYV
        askAIShownTYV = true
    }

    func openPaywallTYV(sourceTYV: String) {
        modelTYV?.requestPremiumTYV(sourceTYV: sourceTYV)
    }

    /// 受限操作的单一入口：未取得有效权益时中止并展示全屏订阅页，绝不继续原操作。
    func requirePremiumTYV(sourceTYV: String, pendingActionTYV: @escaping () -> Void) {
        guard let modelTYV, let subscriptionTYV else { return }
        if subscriptionTYV.isPremiumTYV {
            pendingActionTYV()
            return
        }
        modelTYV.requestPremiumTYV(sourceTYV: sourceTYV, pendingActionTYV: pendingActionTYV)
    }
}
