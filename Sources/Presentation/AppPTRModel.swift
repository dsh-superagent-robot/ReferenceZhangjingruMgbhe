// Architecture: PortsAndAdapters
// Layer: Presentation / Application

import Foundation
import SwiftUI
import StoreKit
import UIKit
import Combine

enum AppPTRSection: String, CaseIterable, Identifiable, Hashable {
    case homePTR
    case translatePTR
    case cameraPTR
    case arPTR
    case conversationPTR
    case chatPTR
    case historyPTR
    case favoritesPTR
    case newsPTR
    case membershipPTR
    case settingsPTR

    var id: String { rawValue }

    var titlePTRValue: String {
        switch self {
        case .homePTR: "首页"
        case .translatePTR: "文本翻译"
        case .cameraPTR: "相机翻译"
        case .arPTR: "AR 实时翻译"
        case .conversationPTR: "语音对话"
        case .chatPTR: "AI 助手"
        case .historyPTR: "历史记录"
        case .favoritesPTR: "我的收藏"
        case .newsPTR: "新闻阅读"
        case .membershipPTR: "会员中心"
        case .settingsPTR: "设置"
        }
    }

    var iconPTRName: String {
        switch self {
        case .homePTR: "house"
        case .translatePTR: "character.book.closed"
        case .cameraPTR: "camera"
        case .arPTR: "arkit"
        case .conversationPTR: "waveform"
        case .chatPTR: "sparkles"
        case .historyPTR: "clock.arrow.circlepath"
        case .favoritesPTR: "star"
        case .newsPTR: "newspaper"
        case .membershipPTR: "crown"
        case .settingsPTR: "gearshape"
        }
    }

    var groupPTRTitle: String {
        switch self {
        case .homePTR, .translatePTR, .cameraPTR, .arPTR: "翻译"
        case .conversationPTR, .chatPTR: "智能"
        case .historyPTR, .favoritesPTR, .newsPTR: "内容"
        case .membershipPTR, .settingsPTR: "账户"
        }
    }
}

enum SettingsPTRPage: String, Hashable, Identifiable {
    case themePTR
    case appIconPTR
    case offlineLanguagesPTR
    case deviceDetailsPTR
    case termsPrivacyPTR
    case privacySettingsPTR
    case serviceConfigPTR
    case keyboardGuidePTR
    case siriShortcutsPTR
    case faceTimePTR
    case aboutPTR

    var id: String { rawValue }

    var titlePTRValue: String {
        switch self {
        case .themePTR: "主题"
        case .appIconPTR: "应用图标"
        case .offlineLanguagesPTR: "离线语言包"
        case .deviceDetailsPTR: "设备详情"
        case .termsPrivacyPTR: "条款与隐私"
        case .privacySettingsPTR: "隐私设置"
        case .serviceConfigPTR: "服务与密钥"
        case .keyboardGuidePTR: "键盘使用指南"
        case .siriShortcutsPTR: "Siri 快捷指令"
        case .faceTimePTR: "通话翻译"
        case .aboutPTR: "关于"
        }
    }
}

enum AppPTRRoute: Hashable {
    case languagePTR(isSource: Bool)
    case expandedPTR(UUID)
    case writingPTR
    case voiceOptionsPTR
    case readingPTR(UUID)
    case newsChannelsPTR
    case newsArticlePTR(String)
    case newsSearchPTR
    case settingsPagePTR(SettingsPTRPage)
    case faceTimeSessionPTR
}

enum PaywallPTRReason: String, Identifiable {
    case welcomePTR
    case membershipPTR
    case featurePTR
    case chatQuotaPTR
    case arQuotaPTR
    case writingQuotaPTR
    case voiceQuotaPTR
    case keyboardPTR

    var id: String { rawValue }

    var headlinePTRValue: String {
        switch self {
        case .welcomePTR: "解锁随身翻译器的全部能力"
        case .membershipPTR: "升级会员，畅享全部功能"
        case .featurePTR: "订阅后即可使用该功能"
        case .chatQuotaPTR: "今日免费对话次数已用完"
        case .arQuotaPTR: "今日免费 AR 翻译次数已用完"
        case .writingQuotaPTR: "今日免费写作工具次数已用完"
        case .voiceQuotaPTR: "今日免费语音对话次数已用完"
        case .keyboardPTR: "解锁专属键盘功能"
        }
    }

    var detailPTRValue: String {
        switch self {
        case .welcomePTR, .membershipPTR:
            "无限翻译、AI 语境信息、语音对话与更多高级功能。"
        case .chatQuotaPTR:
            "订阅后可继续与智能助手不限次数对话。"
        case .arQuotaPTR:
            "订阅后可继续使用 AR 实时翻译。"
        case .writingQuotaPTR:
            "订阅后可继续使用 AI 写作工具。"
        case .voiceQuotaPTR:
            "订阅后可继续使用实时语音对话。"
        case .keyboardPTR:
            "订阅后可解锁键盘扩展的完整能力。"
        case .featurePTR:
            "该功能属于会员权益，订阅后立即生效。"
        }
    }
}

struct PaywallPTRContext: Identifiable {
    let id = UUID()
    var reasonPTRValue: PaywallPTRReason
}

enum AppPTRBootState {
    case loadingPTR
    case readyPTR
    case failedPTR(String)
}

@MainActor
final class AppPTRModel: ObservableObject {
    let settingsPTRValue = AppPTRSettings()
    let subscriptionPTRValue = SubscriptionPTRManager()
    let networkPTRValue = NetworkPTRMonitor()
    let newsPTRValue = NewsPTRStore()
    let speechPTRValue = SpeechPTRManager()
    let translationPTRValue = TranslationPTRService()
    let aiPTRValue = AIPTRService()
    let ocrPTRValue = OCRPTRService()

    @Published private(set) var recordsPTRValue: RecordsPTRStore?
    @Published private(set) var bootPTRState: AppPTRBootState = .loadingPTR
    @Published var sectionPTRValue: AppPTRSection = .homePTR
    @Published var pathPTRValue: [AppPTRRoute] = []
    @Published var isSidebarPTROpen = false
    @Published var paywallPTRContext: PaywallPTRContext?
    @Published var bannerPTRValue: PTRBannerPTR?
    @Published var sharePTRItem: PTRSharePTRItem?
    @Published var safariPTRURL: URL?
    @Published var isModelSheetPTRPresented = false
    @Published var startSpeakingPTRValue = false
    @Published var activeDeepLinkPTRValue: String?
    @Published var writingPTRSeedText = ""
    @Published var insertPTRTranslationText: String?

    private var bannerPTRTask: Task<Void, Never>?

    var isPTRPad: Bool {
        UIDevice.current.userInterfaceIdiom == .pad
    }

    var isPTRPro: Bool {
        subscriptionPTRValue.isPTRPro
    }

    func bootPTRApp() async {
        guard case .loadingPTR = bootPTRState else { return }
        do {
            let filePTRURL = try RecordsPTRAssembly.defaultRecordsFileURL()
            if ProcessInfo.processInfo.arguments.contains("-PTRResetState") {
                try? FileManager.default.removeItem(at: filePTRURL)
            }
            let featurePTRValue = try RecordsPTRAssembly.makePTRFeature(filePTRURL: filePTRURL)
            let storePTRValue = RecordsPTRStore(featurePTRValue: featurePTRValue)
            recordsPTRValue = storePTRValue
            await storePTRValue.loadPTRRecords()
            bootPTRState = .readyPTR
            applyPTRLaunchArguments()
        } catch {
            bootPTRState = .failedPTR(error.localizedDescription)
        }
    }

    private func applyPTRLaunchArguments() {
        let argumentsPTRValue = ProcessInfo.processInfo.arguments
        if let indexPTRValue = argumentsPTRValue.firstIndex(of: "-PTRDeepLink"),
           indexPTRValue + 1 < argumentsPTRValue.count,
           let urlPTRValue = URL(string: argumentsPTRValue[indexPTRValue + 1]) {
            handlePTRURL(urlPTRValue)
        }
        if let indexPTRValue = argumentsPTRValue.firstIndex(of: "-PTRSection"),
           indexPTRValue + 1 < argumentsPTRValue.count,
           let sectionPTRValue = AppPTRSection(rawValue: argumentsPTRValue[indexPTRValue + 1]) {
            navigatePTR(to: sectionPTRValue)
        }
    }

    func navigatePTR(to sectionPTRValue: AppPTRSection) {
        self.sectionPTRValue = sectionPTRValue
        pathPTRValue = []
        isSidebarPTROpen = false
    }

    func pushPTR(_ routePTRValue: AppPTRRoute) {
        pathPTRValue.append(routePTRValue)
    }

    func presentPTRPaywall(_ reasonPTRValue: PaywallPTRReason) {
        paywallPTRContext = PaywallPTRContext(reasonPTRValue: reasonPTRValue)
    }

    func requestPTRReview() {
        if let scenePTRValue = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) {
            SKStoreReviewController.requestReview(in: scenePTRValue)
        }
    }

    func handlePTRURL(_ urlPTRValue: URL) {
        guard urlPTRValue.scheme?.lowercased() == "portabletranslator" else {
            showPTRBanner("不支持的链接", isErrorPTRValue: true)
            return
        }
        let hostPTRValue = (urlPTRValue.host ?? urlPTRValue.pathComponents.dropFirst().first ?? "").lowercased()
        let pathPTRValue = urlPTRValue.path.lowercased()
        switch hostPTRValue {
        case "home":
            navigatePTR(to: .homePTR)
        case "translate":
            navigatePTR(to: .translatePTR)
        case "translation", "history":
            navigatePTR(to: .historyPTR)
        case "camera":
            navigatePTR(to: .cameraPTR)
        case "speech":
            navigatePTR(to: .translatePTR)
            startSpeakingPTRValue = true
        case "favorites":
            navigatePTR(to: .favoritesPTR)
        case "news":
            navigatePTR(to: .newsPTR)
        case "openrateapp":
            requestPTRReview()
        case "keyboard":
            navigatePTR(to: .settingsPTR)
            pushPTR(.settingsPagePTR(.keyboardGuidePTR))
        case "keyboardpaywall":
            presentPTRPaywall(.keyboardPTR)
        case "lswtranslationdetails", "lswnohistory", "lswnofavorites":
            showPTRBanner("该链接仅由桌面小组件使用", isErrorPTRValue: true)
        default:
            if pathPTRValue.contains("favorites") {
                navigatePTR(to: .favoritesPTR)
            } else if pathPTRValue.contains("history") {
                navigatePTR(to: .historyPTR)
            } else {
                showPTRBanner("不支持的链接", isErrorPTRValue: true)
            }
        }
        activeDeepLinkPTRValue = hostPTRValue
    }

    func showPTRBanner(_ messagePTRValue: String, isErrorPTRValue: Bool = false) {
        bannerPTRTask?.cancel()
        let bannerPTRValue = PTRBannerPTR(messagePTRValue: messagePTRValue, isPTRError: isErrorPTRValue)
        withAnimation(.snappy) {
            self.bannerPTRValue = bannerPTRValue
        }
        bannerPTRTask = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                if self?.bannerPTRValue?.id == bannerPTRValue.id {
                    self?.bannerPTRValue = nil
                }
            }
        }
    }

    func presentPTRShare(_ itemsPTRValue: [Any]) {
        sharePTRItem = PTRSharePTRItem(itemsPTRValue: itemsPTRValue)
    }

    func switchPTRToTranslation(withText textPTRValue: String? = nil) {
        navigatePTR(to: .translatePTR)
        if let textPTRValue {
            NotificationCenter.default.post(name: .ptrInsertTranslationText, object: nil, userInfo: ["text": textPTRValue])
        }
    }

    func consumePTRFeatureQuota(_ kindPTRValue: AppPTRSettings.PTRQuotaKind, paywallReasonPTRValue: PaywallPTRReason) -> Bool {
        if isPTRPro { return true }
        let allowedPTRValue = settingsPTRValue.consumePTRQuota(kindPTRValue, isProPTRValue: false)
        if !allowedPTRValue {
            presentPTRPaywall(paywallReasonPTRValue)
        }
        return allowedPTRValue
    }
}

extension Notification.Name {
    static let ptrInsertTranslationText = Notification.Name("ptr.insertTranslationText")
    static let ptrOpenRoute = Notification.Name("ptr.openRoute")
}
