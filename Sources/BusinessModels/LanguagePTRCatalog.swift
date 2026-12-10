// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation

/// 应用支持的翻译语言。新应用自行裁剪语言集合，Google 与 Microsoft 的语言码分别维护。
struct LanguagePTRValue: Identifiable, Hashable, Sendable {
    let codePTRValue: String
    let namePTRChinese: String
    let namePTREnglish: String
    let localePTRIdentifier: String
    let codePTRGoogle: String
    let codePTRMicrosoft: String
    let supportsPTROffline: Bool

    var id: String { codePTRValue }

    var displayPTRName: String { namePTRChinese }

    var isPTRAutomatic: Bool { codePTRValue == LanguagePTRCatalog.automaticPTRCode }
}

enum LanguagePTRCatalog {
    static let automaticPTRCode = "auto"

    static let automaticPTRValue = LanguagePTRValue(
        codePTRValue: automaticPTRCode,
        namePTRChinese: "自动检测",
        namePTREnglish: "Auto Detect",
        localePTRIdentifier: "en-US",
        codePTRGoogle: "auto",
        codePTRMicrosoft: "auto",
        supportsPTROffline: false
    )

    static let allPTRLanguages: [LanguagePTRValue] = [
        LanguagePTRValue(codePTRValue: "zh-Hans", namePTRChinese: "简体中文", namePTREnglish: "Chinese (Simplified)", localePTRIdentifier: "zh-CN", codePTRGoogle: "zh-CN", codePTRMicrosoft: "zh-Hans", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "zh-Hant", namePTRChinese: "繁体中文", namePTREnglish: "Chinese (Traditional)", localePTRIdentifier: "zh-TW", codePTRGoogle: "zh-TW", codePTRMicrosoft: "zh-Hant", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "en", namePTRChinese: "英语", namePTREnglish: "English", localePTRIdentifier: "en-US", codePTRGoogle: "en", codePTRMicrosoft: "en", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "es", namePTRChinese: "西班牙语", namePTREnglish: "Spanish", localePTRIdentifier: "es-ES", codePTRGoogle: "es", codePTRMicrosoft: "es", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "fr", namePTRChinese: "法语", namePTREnglish: "French", localePTRIdentifier: "fr-FR", codePTRGoogle: "fr", codePTRMicrosoft: "fr", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "de", namePTRChinese: "德语", namePTREnglish: "German", localePTRIdentifier: "de-DE", codePTRGoogle: "de", codePTRMicrosoft: "de", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "ja", namePTRChinese: "日语", namePTREnglish: "Japanese", localePTRIdentifier: "ja-JP", codePTRGoogle: "ja", codePTRMicrosoft: "ja", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "ko", namePTRChinese: "韩语", namePTREnglish: "Korean", localePTRIdentifier: "ko-KR", codePTRGoogle: "ko", codePTRMicrosoft: "ko", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "ru", namePTRChinese: "俄语", namePTREnglish: "Russian", localePTRIdentifier: "ru-RU", codePTRGoogle: "ru", codePTRMicrosoft: "ru", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "it", namePTRChinese: "意大利语", namePTREnglish: "Italian", localePTRIdentifier: "it-IT", codePTRGoogle: "it", codePTRMicrosoft: "it", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "pt", namePTRChinese: "葡萄牙语", namePTREnglish: "Portuguese", localePTRIdentifier: "pt-BR", codePTRGoogle: "pt", codePTRMicrosoft: "pt", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "ar", namePTRChinese: "阿拉伯语", namePTREnglish: "Arabic", localePTRIdentifier: "ar-SA", codePTRGoogle: "ar", codePTRMicrosoft: "ar", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "th", namePTRChinese: "泰语", namePTREnglish: "Thai", localePTRIdentifier: "th-TH", codePTRGoogle: "th", codePTRMicrosoft: "th", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "vi", namePTRChinese: "越南语", namePTREnglish: "Vietnamese", localePTRIdentifier: "vi-VN", codePTRGoogle: "vi", codePTRMicrosoft: "vi", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "tr", namePTRChinese: "土耳其语", namePTREnglish: "Turkish", localePTRIdentifier: "tr-TR", codePTRGoogle: "tr", codePTRMicrosoft: "tr", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "hi", namePTRChinese: "印地语", namePTREnglish: "Hindi", localePTRIdentifier: "hi-IN", codePTRGoogle: "hi", codePTRMicrosoft: "hi", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "id", namePTRChinese: "印度尼西亚语", namePTREnglish: "Indonesian", localePTRIdentifier: "id-ID", codePTRGoogle: "id", codePTRMicrosoft: "id", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "nl", namePTRChinese: "荷兰语", namePTREnglish: "Dutch", localePTRIdentifier: "nl-NL", codePTRGoogle: "nl", codePTRMicrosoft: "nl", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "pl", namePTRChinese: "波兰语", namePTREnglish: "Polish", localePTRIdentifier: "pl-PL", codePTRGoogle: "pl", codePTRMicrosoft: "pl", supportsPTROffline: true),
        LanguagePTRValue(codePTRValue: "uk", namePTRChinese: "乌克兰语", namePTREnglish: "Ukrainian", localePTRIdentifier: "uk-UA", codePTRGoogle: "uk", codePTRMicrosoft: "uk", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "sv", namePTRChinese: "瑞典语", namePTREnglish: "Swedish", localePTRIdentifier: "sv-SE", codePTRGoogle: "sv", codePTRMicrosoft: "sv", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "ms", namePTRChinese: "马来语", namePTREnglish: "Malay", localePTRIdentifier: "ms-MY", codePTRGoogle: "ms", codePTRMicrosoft: "ms", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "he", namePTRChinese: "希伯来语", namePTREnglish: "Hebrew", localePTRIdentifier: "he-IL", codePTRGoogle: "iw", codePTRMicrosoft: "he", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "el", namePTRChinese: "希腊语", namePTREnglish: "Greek", localePTRIdentifier: "el-GR", codePTRGoogle: "el", codePTRMicrosoft: "el", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "cs", namePTRChinese: "捷克语", namePTREnglish: "Czech", localePTRIdentifier: "cs-CZ", codePTRGoogle: "cs", codePTRMicrosoft: "cs", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "da", namePTRChinese: "丹麦语", namePTREnglish: "Danish", localePTRIdentifier: "da-DK", codePTRGoogle: "da", codePTRMicrosoft: "da", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "fi", namePTRChinese: "芬兰语", namePTREnglish: "Finnish", localePTRIdentifier: "fi-FI", codePTRGoogle: "fi", codePTRMicrosoft: "fi", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "nb", namePTRChinese: "挪威语", namePTREnglish: "Norwegian", localePTRIdentifier: "nb-NO", codePTRGoogle: "no", codePTRMicrosoft: "nb", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "ro", namePTRChinese: "罗马尼亚语", namePTREnglish: "Romanian", localePTRIdentifier: "ro-RO", codePTRGoogle: "ro", codePTRMicrosoft: "ro", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "hu", namePTRChinese: "匈牙利语", namePTREnglish: "Hungarian", localePTRIdentifier: "hu-HU", codePTRGoogle: "hu", codePTRMicrosoft: "hu", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "fa", namePTRChinese: "波斯语", namePTREnglish: "Persian", localePTRIdentifier: "fa-IR", codePTRGoogle: "fa", codePTRMicrosoft: "fa", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "bn", namePTRChinese: "孟加拉语", namePTREnglish: "Bengali", localePTRIdentifier: "bn-BD", codePTRGoogle: "bn", codePTRMicrosoft: "bn", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "ta", namePTRChinese: "泰米尔语", namePTREnglish: "Tamil", localePTRIdentifier: "ta-IN", codePTRGoogle: "ta", codePTRMicrosoft: "ta", supportsPTROffline: false),
        LanguagePTRValue(codePTRValue: "ur", namePTRChinese: "乌尔都语", namePTREnglish: "Urdu", localePTRIdentifier: "ur-PK", codePTRGoogle: "ur", codePTRMicrosoft: "ur", supportsPTROffline: false)
    ]

    static let sourcePTRChoices: [LanguagePTRValue] = [automaticPTRValue] + allPTRLanguages
    static let targetPTRChoices: [LanguagePTRValue] = allPTRLanguages

    static func languagePTR(forPTRCode codePTRValue: String) -> LanguagePTRValue? {
        if codePTRValue == automaticPTRCode { return automaticPTRValue }
        return allPTRLanguages.first { $0.codePTRValue == codePTRValue }
    }

    static func displayPTRName(forPTRCode codePTRValue: String) -> String {
        languagePTR(forPTRCode: codePTRValue)?.namePTRChinese ?? codePTRValue
    }

    static func displayPTREnglishName(forPTRCode codePTRValue: String) -> String {
        languagePTR(forPTRCode: codePTRValue)?.namePTREnglish ?? codePTRValue
    }
}
