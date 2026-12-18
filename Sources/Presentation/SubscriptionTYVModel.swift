// Architecture: FunctionalCoreShell
// Layer: Application / Subscription
import Foundation
import StoreKit
import SwiftUI

enum SubscriptionTYVPlan: String, CaseIterable, Identifiable, Sendable {
    case weekly = "com.scan.convert.halo.week.ye"
    case yearly = "com.scan.convert.halo.year.ye"

    var id: String { rawValue }

    var codeTYV: Int {
        switch self {
        case .weekly: 32
        case .yearly: 31
        }
    }

    var titleTYV: String {
        switch self {
        case .weekly: "周会员"
        case .yearly: "年会员"
        }
    }

    var periodTYV: String {
        switch self {
        case .weekly: "每周"
        case .yearly: "每年"
        }
    }

    var fallbackPriceTYV: String {
        switch self {
        case .weekly: "¥7.99"
        case .yearly: "¥39.99"
        }
    }

    var subtitleTYV: String {
        switch self {
        case .weekly: "先享 3 天试用，之后按周续订"
        case .yearly: "全年无限使用，性价比更高"
        }
    }
}

@MainActor
final class SubscriptionTYVModel: ObservableObject {
    @Published var productsTYV: [Product] = []
    @Published var isPremiumTYV = false
    @Published var isLoadingTYV = false
    @Published var isPurchasingTYV = false
    @Published var messageTYV: String?
    @Published var trialEligibleTYV = true
    @Published var selectedPlanTYV: SubscriptionTYVPlan = .yearly
    @Published var trialEnabledTYV = true
    @Published var lastPurchaseSucceededTYV = false
    @Published var sourceTYV = "upgrade button"

    private var transactionListenerTYV: Task<Void, Never>?

    init() {
        startTransactionListenerTYV()
        Task { await refreshEntitlementsTYV(); await loadProductsTYV() }
    }

    deinit {
        transactionListenerTYV?.cancel()
    }

    func startTransactionListenerTYV() {
        transactionListenerTYV?.cancel()
        transactionListenerTYV = Task(priority: .background) { [weak self] in
            for await result in StoreKit.Transaction.updates {
                guard let self else { return }
                await self.handleTransactionTYV(result)
            }
        }
    }

    private func handleTransactionTYV(_ result: VerificationResult<StoreKit.Transaction>) async {
        guard case .verified(let transaction) = result else {
            await refreshEntitlementsTYV()
            return
        }
        await transaction.finish()
        await refreshEntitlementsTYV()
    }

    func loadProductsTYV() async {
        let idsTYV = SubscriptionTYVPlan.allCases.map(\.rawValue)
        do {
            let loadedTYV = try await Product.products(for: idsTYV)
            productsTYV = loadedTYV.sorted { $0.price < $1.price }
        } catch {
            productsTYV = []
        }
    }

    func productTYV(forTYV plan: SubscriptionTYVPlan) -> Product? {
        productsTYV.first { $0.id == plan.rawValue }
    }

    func priceTYV(forTYV plan: SubscriptionTYVPlan) -> String {
        productTYV(forTYV: plan)?.displayPrice ?? plan.fallbackPriceTYV
    }

    func refreshEntitlementsTYV() async {
        var premiumTYV = false
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if transaction.revocationDate == nil,
               transaction.expirationDate.map({ $0 > Date() }) ?? true {
                if SubscriptionTYVPlan(rawValue: transaction.productID) != nil {
                    premiumTYV = true
                }
            }
        }
        isPremiumTYV = premiumTYV
        if let subscriptionInfoTYV = productTYV(forTYV: .weekly)?.subscription {
            trialEligibleTYV = await subscriptionInfoTYV.isEligibleForIntroOffer
        } else {
            trialEligibleTYV = true
        }
    }

    /// 只有当购买成功并验证通过时才返回 true；取消、失败返回 false。
    func purchaseTYV(planTYV: SubscriptionTYVPlan) async -> Bool {
        guard !isPurchasingTYV else { return false }
        isPurchasingTYV = true
        defer { isPurchasingTYV = false }
        messageTYV = nil
        guard let productTYV = productTYV(forTYV: planTYV) else {
            messageTYV = "暂时无法连接商店，请稍后重试。"
            return false
        }
        do {
            let resultTYV = try await productTYV.purchase()
            switch resultTYV {
            case .success(let verificationTYV):
                switch verificationTYV {
                case .verified(let transactionTYV):
                    await transactionTYV.finish()
                    await refreshEntitlementsTYV()
                    lastPurchaseSucceededTYV = isPremiumTYV
                    return isPremiumTYV
                case .unverified:
                    messageTYV = "购买校验失败，请稍后重试。"
                    return false
                }
            case .userCancelled:
                return false
            case .pending:
                messageTYV = "购买正在等待确认。"
                return false
            @unknown default:
                return false
            }
        } catch {
            messageTYV = "购买失败：\(error.localizedDescription)"
            return false
        }
    }

    func restoreTYV() async -> Bool {
        guard !isLoadingTYV else { return false }
        isLoadingTYV = true
        messageTYV = nil
        defer { isLoadingTYV = false }
        do {
            try await AppStore.sync()
            await refreshEntitlementsTYV()
            if isPremiumTYV {
                messageTYV = "已恢复购买权益。"
                return true
            } else {
                messageTYV = "未找到可恢复的订阅。"
                return false
            }
        } catch {
            messageTYV = "恢复购买失败：\(error.localizedDescription)"
            return false
        }
    }
}
