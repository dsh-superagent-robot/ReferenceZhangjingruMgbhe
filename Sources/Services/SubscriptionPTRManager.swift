// Architecture: PortsAndAdapters
// Layer: Application

import Foundation
import StoreKit
import Combine

struct SubscriptionPTRPlan: Identifiable, Equatable, Sendable {
    let id: String
    let productPTRID: String
    let titlePTRValue: String
    let subtitlePTRValue: String
    let displayPTRPrice: String
    let periodPTRValue: String
    let trialPTRDescription: String
    let isPTRFeatured: Bool
    let storePTRProduct: Product?

    static func == (lhsPTRValue: SubscriptionPTRPlan, rhsPTRValue: SubscriptionPTRPlan) -> Bool {
        lhsPTRValue.id == rhsPTRValue.id
            && lhsPTRValue.displayPTRPrice == rhsPTRValue.displayPTRPrice
            && lhsPTRValue.storePTRProduct?.id == rhsPTRValue.storePTRProduct?.id
    }
}

@MainActor
final class SubscriptionPTRManager: ObservableObject {
    static let weeklyPTRProductID = "com.translation.offline.mist.week.jr"
    static let yearlyPTRProductID = "com.translation.offline.mist.year.jr"

    @Published private(set) var plansPTRValue: [SubscriptionPTRPlan] = SubscriptionPTRManager.fallbackPTRPlans
    @Published private(set) var isPTRPro = false
    @Published private(set) var isLoadingPTRValue = false
    @Published var errorPTRMessage: String?
    @Published var statusPTRMessage: String?

    private var updatesPTRTask: Task<Void, Never>?

    init() {
        updatesPTRTask = Task { [weak self] in
            await self?.refreshPTREntitlements()
            await self?.loadPTRProducts()
        }
    }

    deinit {
        updatesPTRTask?.cancel()
    }

    static var fallbackPTRPlans: [SubscriptionPTRPlan] {
        [
            SubscriptionPTRPlan(
                id: "weekly",
                productPTRID: weeklyPTRProductID,
                titlePTRValue: "周会员",
                subtitlePTRValue: "每周自动续订，随时取消",
                displayPTRPrice: "US$7.99",
                periodPTRValue: "每周",
                trialPTRDescription: "免费试用 3 天",
                isPTRFeatured: false,
                storePTRProduct: nil
            ),
            SubscriptionPTRPlan(
                id: "yearly",
                productPTRID: yearlyPTRProductID,
                titlePTRValue: "年会员",
                subtitlePTRValue: "一次订阅，全年畅用",
                displayPTRPrice: "US$39.99",
                periodPTRValue: "每年",
                trialPTRDescription: "",
                isPTRFeatured: true,
                storePTRProduct: nil
            )
        ]
    }

    func loadPTRProducts() async {
        isLoadingPTRValue = true
        defer { isLoadingPTRValue = false }
        do {
            let productsPTRValue = try await Product.products(for: [
                SubscriptionPTRManager.weeklyPTRProductID,
                SubscriptionPTRManager.yearlyPTRProductID
            ])
            guard !productsPTRValue.isEmpty else {
                plansPTRValue = SubscriptionPTRManager.fallbackPTRPlans
                return
            }
            var newPTRPlans: [SubscriptionPTRPlan] = []
            for productPTRValue in productsPTRValue {
                let isWeeklyPTRValue = productPTRValue.id == SubscriptionPTRManager.weeklyPTRProductID
                let trialPTRValue: String
                if let introductoryPTRValue = productPTRValue.subscription?.introductoryOffer,
                   introductoryPTRValue.paymentMode == .freeTrial {
                    trialPTRValue = "免费试用 \(introductoryPTRValue.period.value) \(introductoryPTRValue.period.unit.localizedPTRDescription)"
                } else {
                    trialPTRValue = ""
                }
                newPTRPlans.append(
                    SubscriptionPTRPlan(
                        id: isWeeklyPTRValue ? "weekly" : "yearly",
                        productPTRID: productPTRValue.id,
                        titlePTRValue: isWeeklyPTRValue ? "周会员" : "年会员",
                        subtitlePTRValue: isWeeklyPTRValue ? "每周自动续订，随时取消" : "一次订阅，全年畅用",
                        displayPTRPrice: productPTRValue.displayPrice,
                        periodPTRValue: isWeeklyPTRValue ? "每周" : "每年",
                        trialPTRDescription: trialPTRValue,
                        isPTRFeatured: !isWeeklyPTRValue,
                        storePTRProduct: productPTRValue
                    )
                )
            }
            plansPTRValue = newPTRPlans.sorted { lhsPTRValue, rhsPTRValue in
                lhsPTRValue.id == "weekly" && rhsPTRValue.id == "yearly"
            }
            errorPTRMessage = nil
        } catch {
            plansPTRValue = SubscriptionPTRManager.fallbackPTRPlans
            errorPTRMessage = "暂时无法读取商店价格，请稍后重试。"
        }
    }

    func refreshPTREntitlements() async {
        var proPTRValue = false
        for await resultPTRValue in Transaction.currentEntitlements {
            guard case .verified(let transactionPTRValue) = resultPTRValue else { continue }
            guard transactionPTRValue.revocationDate == nil else { continue }
            if transactionPTRValue.productID == SubscriptionPTRManager.weeklyPTRProductID
                || transactionPTRValue.productID == SubscriptionPTRManager.yearlyPTRProductID {
                if let expirationPTRValue = transactionPTRValue.expirationDate,
                   expirationPTRValue < Date() {
                    continue
                }
                proPTRValue = true
            }
        }
        isPTRPro = proPTRValue
    }

    func purchasePTRPlan(_ planPTRValue: SubscriptionPTRPlan) async {
        guard let productPTRValue = planPTRValue.storePTRProduct else {
            errorPTRMessage = "暂时无法连接 App Store，请确认商品已在 App Store Connect 配置后重试。"
            return
        }
        isLoadingPTRValue = true
        errorPTRMessage = nil
        defer { isLoadingPTRValue = false }
        do {
            let resultPTRValue = try await productPTRValue.purchase()
            switch resultPTRValue {
            case .success(let verificationPTRValue):
                guard case .verified(let transactionPTRValue) = verificationPTRValue else {
                    errorPTRMessage = "购买校验失败，请稍后重试。"
                    return
                }
                await transactionPTRValue.finish()
                await refreshPTREntitlements()
                statusPTRMessage = isPTRPro ? "订阅成功，欢迎使用会员功能。" : "购买已完成，正在同步订阅状态。"
            case .pending:
                statusPTRMessage = "购买正在等待确认。"
            case .userCancelled:
                statusPTRMessage = nil
            @unknown default:
                statusPTRMessage = nil
            }
        } catch {
            errorPTRMessage = error.localizedDescription
        }
    }

    func restorePTRPurchases() async {
        isLoadingPTRValue = true
        errorPTRMessage = nil
        defer { isLoadingPTRValue = false }
        do {
            try await AppStore.sync()
            await refreshPTREntitlements()
            statusPTRMessage = isPTRPro ? "已恢复购买。" : "没有找到可恢复的订阅。"
        } catch {
            errorPTRMessage = error.localizedDescription
        }
    }
}

private extension Product.SubscriptionPeriod.Unit {
    var localizedPTRDescription: String {
        switch self {
        case .day: "天"
        case .week: "周"
        case .month: "月"
        case .year: "年"
        @unknown default: ""
        }
    }
}
