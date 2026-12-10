// Architecture: PortsAndAdapters
// Layer: Presentation / Application

import Foundation
import Combine

@MainActor
final class AppPTRSettings: ObservableObject {
    enum PTRAppearanceMode: String, CaseIterable, Identifiable {
        case systemPTR
        case lightPTR
        case darkPTR

        var id: String { rawValue }

        var displayPTRName: String {
            switch self {
            case .systemPTR: "跟随系统"
            case .lightPTR: "浅色"
            case .darkPTR: "深色"
            }
        }
    }

    enum PTRQuotaKind: String, CaseIterable {
        case chatPTR
        case contextualPTR
        case writingPTR
        case arPTR
        case conversationPTR
    }

    private enum KeysPTR {
        static let sourceLanguage = "ptr.sourceLanguage"
        static let targetLanguage = "ptr.targetLanguage"
        static let themeId = "appThemeId"
        static let appearance = "appAppearanceMode"
        static let onboarding = "ptr.hasCompletedOnboarding"
        static let welcomePaywall = "welcomePaywallPresented"
        static let translationModel = "translationModel"
        static let dailyStamp = "ptr.quota.day"
        static let googleKey = "ptr.service.googleKey"
        static let microsoftKey = "ptr.service.microsoftKey"
        static let microsoftRegion = "ptr.service.microsoftRegion"
        static let aiEndpoint = "ptr.service.aiEndpoint"
        static let aiKey = "ptr.service.aiKey"
        static let aiModel = "ptr.service.aiModel"
        static let ocrProvider = "ptr.service.ocrProvider"
        static let newsEndpoint = "ptr.service.newsEndpoint"
        static let newsKey = "ptr.service.newsKey"
        static let preferCloud = "ptr.service.preferCloud"
        static let suggestionDismissed = "ptr.suggestions.dismissed"
        static let seedVersion = "ptr.seed.version"
    }

    @Published var sourcePTRLanguageCode: String {
        didSet { defaultsPTR.set(sourcePTRLanguageCode, forKey: KeysPTR.sourceLanguage) }
    }
    @Published var targetPTRLanguageCode: String {
        didSet { defaultsPTR.set(targetPTRLanguageCode, forKey: KeysPTR.targetLanguage) }
    }
    @Published var themePTRIdentifier: String {
        didSet { defaultsPTR.set(themePTRIdentifier, forKey: KeysPTR.themeId) }
    }
    @Published var appearancePTRMode: PTRAppearanceMode {
        didSet { defaultsPTR.set(appearancePTRMode.rawValue, forKey: KeysPTR.appearance) }
    }
    @Published var hasPTRCompletedOnboarding: Bool {
        didSet { defaultsPTR.set(hasPTRCompletedOnboarding, forKey: KeysPTR.onboarding) }
    }
    @Published var welcomePTRPaywallPresented: Bool {
        didSet { defaultsPTR.set(welcomePTRPaywallPresented, forKey: KeysPTR.welcomePaywall) }
    }
    @Published var translationPTRModel: String {
        didSet { defaultsPTR.set(translationPTRModel, forKey: KeysPTR.translationModel) }
    }
    @Published var soundEffectsPTREnabled: Bool {
        didSet { defaultsPTR.set(soundEffectsPTREnabled, forKey: "soundEffects") }
    }
    @Published var isPTRShowRecentsEnabled: Bool {
        didSet { defaultsPTR.set(isPTRShowRecentsEnabled, forKey: "isShowRecentsEnabled") }
    }
    @Published var isPTROnDeviceTranslationEnabled: Bool {
        didSet { defaultsPTR.set(isPTROnDeviceTranslationEnabled, forKey: "isOnDeviceTranslationEnabled") }
    }
    @Published var shouldPTRShowSuggestions: Bool {
        didSet { defaultsPTR.set(shouldPTRShowSuggestions, forKey: "shouldShowSuggestions") }
    }
    @Published var isPTRAIContextualizationEnabled: Bool {
        didSet { defaultsPTR.set(isPTRAIContextualizationEnabled, forKey: "isAiContextualizationEnabled") }
    }
    @Published var isPTRAITransliterationEnabled: Bool {
        didSet {
            defaultsPTR.set(isPTRAITransliterationEnabled, forKey: "isAiTransliterationEnabled")
            if isPTRAITransliterationEnabled { isPTRTransliterationEnabled = true }
        }
    }
    @Published var isPTRAIVoicesEnabled: Bool {
        didSet { defaultsPTR.set(isPTRAIVoicesEnabled, forKey: "isAiVoicesEnabled") }
    }
    @Published var isPTRAITranslationsEnabled: Bool {
        didSet { defaultsPTR.set(isPTRAITranslationsEnabled, forKey: "isAiTranslationsEnabled") }
    }
    @Published var isPTRTransliterationEnabled: Bool {
        didSet {
            defaultsPTR.set(isPTRTransliterationEnabled, forKey: "transliteration")
            if !isPTRTransliterationEnabled { isPTRAITransliterationEnabled = false }
        }
    }
    @Published var pushPTRNotificationsEnabled: Bool {
        didSet { defaultsPTR.set(pushPTRNotificationsEnabled, forKey: "pushNotificationsEnabled") }
    }
    @Published var personalizedPTRAdsEnabled: Bool {
        didSet { defaultsPTR.set(personalizedPTRAdsEnabled, forKey: "personalizedAdsEnabled") }
    }
    @Published var sharePTRAnalyticsEnabled: Bool {
        didSet { defaultsPTR.set(sharePTRAnalyticsEnabled, forKey: "shareAnalyticsEnabled") }
    }
    @Published var sharePTRPerformanceEnabled: Bool {
        didSet { defaultsPTR.set(sharePTRPerformanceEnabled, forKey: "sharePerformanceEnabled") }
    }
    @Published var voicePTRConversationMode: String {
        didSet { defaultsPTR.set(voicePTRConversationMode, forKey: "AirVoiceTrasnlation.voiceSelectedMode") }
    }
    @Published var feedbackPTRAppeared: Bool {
        didSet { defaultsPTR.set(feedbackPTRAppeared, forKey: "AirVoiceTrasnlation.feedbackAppeared") }
    }
    @Published var aiPTRVoiceSpeed: Double {
        didSet { defaultsPTR.set(aiPTRVoiceSpeed, forKey: "ptr.voice.speed") }
    }
    @Published var aiPTRVoiceIdentifier: String {
        didSet { defaultsPTR.set(aiPTRVoiceIdentifier, forKey: "ai_voice") }
    }
    @Published var hasPTRDismissedSuggestions: Bool {
        didSet { defaultsPTR.set(hasPTRDismissedSuggestions, forKey: KeysPTR.suggestionDismissed) }
    }
    @Published var downloadedPTRLanguageCodes: [String] {
        didSet { defaultsPTR.set(downloadedPTRLanguageCodes, forKey: "ptr.downloaded.languages") }
    }
    @Published var alternatePTRIconName: String {
        didSet { defaultsPTR.set(alternatePTRIconName, forKey: "ptr.alternateIcon") }
    }
    @Published var savePTRCameraToLibrary: Bool {
        didSet { defaultsPTR.set(savePTRCameraToLibrary, forKey: "writeFilesToPhoneLibrary") }
    }

    @Published var googlePTRAPIKey: String {
        didSet { keychainPTR.writePTRValue(googlePTRAPIKey, forPTRKey: KeysPTR.googleKey) }
    }
    @Published var microsoftPTRAPIKey: String {
        didSet { keychainPTR.writePTRValue(microsoftPTRAPIKey, forPTRKey: KeysPTR.microsoftKey) }
    }
    @Published var microsoftPTRRegion: String {
        didSet { defaultsPTR.set(microsoftPTRRegion, forKey: KeysPTR.microsoftRegion) }
    }
    @Published var aiPTREndpoint: String {
        didSet { defaultsPTR.set(aiPTREndpoint, forKey: KeysPTR.aiEndpoint) }
    }
    @Published var aiPTRAPIKey: String {
        didSet { keychainPTR.writePTRValue(aiPTRAPIKey, forPTRKey: KeysPTR.aiKey) }
    }
    @Published var aiPTRModel: String {
        didSet { defaultsPTR.set(aiPTRModel, forKey: KeysPTR.aiModel) }
    }
    @Published var ocrPTRProvider: String {
        didSet { defaultsPTR.set(ocrPTRProvider, forKey: KeysPTR.ocrProvider) }
    }
    @Published var newsPTREndpoint: String {
        didSet { defaultsPTR.set(newsPTREndpoint, forKey: KeysPTR.newsEndpoint) }
    }
    @Published var newsPTRAPIKey: String {
        didSet { keychainPTR.writePTRValue(newsPTRAPIKey, forPTRKey: KeysPTR.newsKey) }
    }
    @Published var preferPTRCloudTranslation: Bool {
        didSet { defaultsPTR.set(preferPTRCloudTranslation, forKey: KeysPTR.preferCloud) }
    }

    @Published var quotaPTRUsage: [String: Int] = [:]

    private let defaultsPTR: UserDefaults
    private let keychainPTR: KeychainPTRStore

    init(defaultsPTRValue: UserDefaults = .standard, keychainPTRValue: KeychainPTRStore = .sharedPTRValue) {
        self.defaultsPTR = defaultsPTRValue
        self.keychainPTR = keychainPTRValue

        if ProcessInfo.processInfo.arguments.contains("-PTRResetState") {
            let domainPTRValue = Bundle.main.bundleIdentifier ?? "com.translation.offline.mist"
            defaultsPTRValue.removePersistentDomain(forName: domainPTRValue)
            defaultsPTRValue.synchronize()
        }

        sourcePTRLanguageCode = defaultsPTR.string(forKey: KeysPTR.sourceLanguage) ?? "zh-Hans"
        targetPTRLanguageCode = defaultsPTR.string(forKey: KeysPTR.targetLanguage) ?? "en"
        themePTRIdentifier = defaultsPTR.string(forKey: KeysPTR.themeId) ?? ThemePTRPalette.defaultPTRIdentifier
        appearancePTRMode = PTRAppearanceMode(rawValue: defaultsPTR.string(forKey: KeysPTR.appearance) ?? "") ?? .systemPTR
        hasPTRCompletedOnboarding = defaultsPTR.bool(forKey: KeysPTR.onboarding)
        welcomePTRPaywallPresented = defaultsPTR.bool(forKey: KeysPTR.welcomePaywall)
        translationPTRModel = defaultsPTR.string(forKey: KeysPTR.translationModel) ?? "标准翻译"
        soundEffectsPTREnabled = defaultsPTR.object(forKey: "soundEffects") as? Bool ?? true
        isPTRShowRecentsEnabled = defaultsPTR.object(forKey: "isShowRecentsEnabled") as? Bool ?? true
        isPTROnDeviceTranslationEnabled = defaultsPTR.object(forKey: "isOnDeviceTranslationEnabled") as? Bool ?? true
        shouldPTRShowSuggestions = defaultsPTR.object(forKey: "shouldShowSuggestions") as? Bool ?? true
        isPTRAIContextualizationEnabled = defaultsPTR.object(forKey: "isAiContextualizationEnabled") as? Bool ?? true
        isPTRAITransliterationEnabled = defaultsPTR.object(forKey: "isAiTransliterationEnabled") as? Bool ?? true
        isPTRAIVoicesEnabled = defaultsPTR.object(forKey: "isAiVoicesEnabled") as? Bool ?? true
        isPTRAITranslationsEnabled = defaultsPTR.object(forKey: "isAiTranslationsEnabled") as? Bool ?? true
        isPTRTransliterationEnabled = defaultsPTR.object(forKey: "transliteration") as? Bool ?? false
        pushPTRNotificationsEnabled = defaultsPTR.object(forKey: "pushNotificationsEnabled") as? Bool ?? false
        personalizedPTRAdsEnabled = defaultsPTR.object(forKey: "personalizedAdsEnabled") as? Bool ?? false
        sharePTRAnalyticsEnabled = defaultsPTR.object(forKey: "shareAnalyticsEnabled") as? Bool ?? true
        sharePTRPerformanceEnabled = defaultsPTR.object(forKey: "sharePerformanceEnabled") as? Bool ?? false
        voicePTRConversationMode = defaultsPTR.string(forKey: "AirVoiceTrasnlation.voiceSelectedMode") ?? "handsfree"
        feedbackPTRAppeared = defaultsPTR.bool(forKey: "AirVoiceTrasnlation.feedbackAppeared")
        aiPTRVoiceSpeed = defaultsPTR.object(forKey: "ptr.voice.speed") as? Double ?? 50
        aiPTRVoiceIdentifier = defaultsPTR.string(forKey: "ai_voice") ?? "alloy"
        hasPTRDismissedSuggestions = defaultsPTR.bool(forKey: KeysPTR.suggestionDismissed)
        downloadedPTRLanguageCodes = defaultsPTR.stringArray(forKey: "ptr.downloaded.languages") ?? ["zh-Hans", "en"]
        alternatePTRIconName = defaultsPTR.string(forKey: "ptr.alternateIcon") ?? ""
        savePTRCameraToLibrary = defaultsPTR.object(forKey: "writeFilesToPhoneLibrary") as? Bool ?? false
        googlePTRAPIKey = keychainPTRValue.readPTRValue(forPTRKey: KeysPTR.googleKey)
        microsoftPTRAPIKey = keychainPTRValue.readPTRValue(forPTRKey: KeysPTR.microsoftKey)
        microsoftPTRRegion = defaultsPTR.string(forKey: KeysPTR.microsoftRegion) ?? "global"
        aiPTREndpoint = defaultsPTR.string(forKey: KeysPTR.aiEndpoint) ?? ""
        aiPTRAPIKey = keychainPTRValue.readPTRValue(forPTRKey: KeysPTR.aiKey)
        aiPTRModel = defaultsPTR.string(forKey: KeysPTR.aiModel) ?? "gpt-4o-mini"
        ocrPTRProvider = defaultsPTR.string(forKey: KeysPTR.ocrProvider) ?? "vision"
        newsPTREndpoint = defaultsPTR.string(forKey: KeysPTR.newsEndpoint) ?? ""
        newsPTRAPIKey = keychainPTRValue.readPTRValue(forPTRKey: KeysPTR.newsKey)
        preferPTRCloudTranslation = defaultsPTR.bool(forKey: KeysPTR.preferCloud)
        resetPTRQuotaIfNeeded()
        quotaPTRUsage = defaultsPTR.dictionary(forKey: "ptr.quota.usage") as? [String: Int] ?? [:]
    }

    var servicePTRConfiguration: ServicePTRConfiguration {
        ServicePTRConfiguration(
            googlePTRAPIKey: googlePTRAPIKey,
            microsoftPTRAPIKey: microsoftPTRAPIKey,
            microsoftPTRRegion: microsoftPTRRegion,
            aiPTREndpoint: aiPTREndpoint,
            aiPTRAPIKey: aiPTRAPIKey,
            aiPTRModel: aiPTRModel,
            ocrPTRProvider: ocrPTRProvider,
            newsPTREndpoint: newsPTREndpoint,
            newsPTRAPIKey: newsPTRAPIKey,
            preferPTRCloudTranslation: preferPTRCloudTranslation
        )
    }

    var sourcePTRLanguage: LanguagePTRValue {
        LanguagePTRCatalog.languagePTR(forPTRCode: sourcePTRLanguageCode) ?? LanguagePTRCatalog.automaticPTRValue
    }

    var targetPTRLanguage: LanguagePTRValue {
        LanguagePTRCatalog.languagePTR(forPTRCode: targetPTRLanguageCode)
            ?? LanguagePTRCatalog.languagePTR(forPTRCode: "en")
            ?? LanguagePTRCatalog.automaticPTRValue
    }

    func swapPTRLanguages() {
        guard !sourcePTRLanguage.isPTRAutomatic else {
            sourcePTRLanguageCode = targetPTRLanguageCode
            targetPTRLanguageCode = "en"
            return
        }
        let oldPTRValue = sourcePTRLanguageCode
        sourcePTRLanguageCode = targetPTRLanguageCode
        targetPTRLanguageCode = oldPTRValue
    }

    func setPTRSourceLanguage(_ languagePTRValue: LanguagePTRValue) {
        guard !languagePTRValue.isPTRAutomatic else {
            sourcePTRLanguageCode = LanguagePTRCatalog.automaticPTRCode
            return
        }
        if languagePTRValue.codePTRValue == targetPTRLanguageCode {
            targetPTRLanguageCode = sourcePTRLanguageCode == LanguagePTRCatalog.automaticPTRCode ? "en" : sourcePTRLanguageCode
        }
        sourcePTRLanguageCode = languagePTRValue.codePTRValue.isEmpty ? "zh-Hans" : languagePTRValue.codePTRValue
    }

    func setPTRTargetLanguage(_ languagePTRValue: LanguagePTRValue) {
        if languagePTRValue.codePTRValue == sourcePTRLanguageCode {
            sourcePTRLanguageCode = targetPTRLanguageCode
        }
        targetPTRLanguageCode = languagePTRValue.codePTRValue
    }

    private func resetPTRQuotaIfNeeded() {
        let formatterPTRValue = DateFormatter()
        formatterPTRValue.dateFormat = "yyyy-MM-dd"
        formatterPTRValue.locale = Locale(identifier: "zh_CN")
        let todayPTRValue = formatterPTRValue.string(from: Date())
        let savedPTRValue = defaultsPTR.string(forKey: KeysPTR.dailyStamp)
        if savedPTRValue != todayPTRValue {
            defaultsPTR.set(todayPTRValue, forKey: KeysPTR.dailyStamp)
            defaultsPTR.removeObject(forKey: "ptr.quota.usage")
        }
    }

    func remainingPTRQuota(_ kindPTRValue: PTRQuotaKind, isProPTRValue: Bool) -> Int {
        if isProPTRValue { return Int.max }
        let freePTRValue: Int
        switch kindPTRValue {
        case .chatPTR: freePTRValue = 5
        case .contextualPTR: freePTRValue = 3
        case .writingPTR: freePTRValue = 5
        case .arPTR: freePTRValue = 5
        case .conversationPTR: freePTRValue = 10
        }
        return max(0, freePTRValue - (quotaPTRUsage[kindPTRValue.rawValue] ?? 0))
    }

    @discardableResult
    func consumePTRQuota(_ kindPTRValue: PTRQuotaKind, isProPTRValue: Bool) -> Bool {
        if isProPTRValue { return true }
        guard remainingPTRQuota(kindPTRValue, isProPTRValue: false) > 0 else { return false }
        quotaPTRUsage[kindPTRValue.rawValue] = (quotaPTRUsage[kindPTRValue.rawValue] ?? 0) + 1
        defaultsPTR.set(quotaPTRUsage, forKey: "ptr.quota.usage")
        return true
    }

    func resetPTRQuotaUsage() {
        quotaPTRUsage = [:]
        defaultsPTR.removeObject(forKey: "ptr.quota.usage")
    }

    func resetPTRAllPreferences() {
        let domainPTRValue = Bundle.main.bundleIdentifier ?? "com.translation.offline.mist"
        defaultsPTR.removePersistentDomain(forName: domainPTRValue)
    }
}
