// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation
import NaturalLanguage

enum TranslationPTRState: String, Sendable {
    case emptyPTR
    case writingPTR
    case translatingPTR
    case regeneratingTranslationPTR
    case translatedPTR
    case regeneratedTranslationPTR
    case translationOverridePTR
    case failedPTR
    case speakingPTR
    case sourceAndTargetLanguagesAreEqualPTR
    case inconsistentStatePTR
    case emptyTranslationPTR
    case timeoutPTR
}

struct TranslationPTRRequest: Sendable {
    var textPTRValue: String
    var sourcePTRLanguageCode: String
    var targetPTRLanguageCode: String
    var preferPTROffline: Bool
    var modelPTRValue: String
    var wantsPTRTransliteration: Bool
}

struct TranslationPTRResponse: Sendable, Equatable {
    var translatedPTRText: String
    var transliteratedPTRText: String
    var detectedPTRLanguageCode: String
    var enginePTRName: String
}

struct TranslationPTRDetectedLanguage: Sendable {
    var languagePTRCode: String
    var confidencePTRValue: Double
}

enum TranslationPTRLanguageDetector {
    static func detectPTRLanguage(_ textPTRValue: String) -> TranslationPTRDetectedLanguage? {
        let trimmedPTRValue = textPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPTRValue.isEmpty else { return nil }
        let recognizerPTRValue = NLLanguageRecognizer()
        recognizerPTRValue.processString(trimmedPTRValue)
        let hypothesesPTRValue = recognizerPTRValue.languageHypotheses(withMaximum: 3)
        guard let bestPTRValue = hypothesesPTRValue.max(by: { $0.value < $1.value }) else { return nil }
        let mappedPTRValue = mapPTRLanguage(bestPTRValue.key)
        return TranslationPTRDetectedLanguage(
            languagePTRCode: mappedPTRValue,
            confidencePTRValue: bestPTRValue.value
        )
    }

    static func mapPTRLanguage(_ identifierPTRValue: NLLanguage) -> String {
        switch identifierPTRValue.rawValue {
        case "zh-Hans": "zh-Hans"
        case "zh-Hant": "zh-Hant"
        case "en": "en"
        case "es": "es"
        case "fr": "fr"
        case "de": "de"
        case "ja": "ja"
        case "ko": "ko"
        case "ru": "ru"
        case "it": "it"
        case "pt": "pt"
        case "ar": "ar"
        case "th": "th"
        case "vi": "vi"
        case "tr": "tr"
        case "hi": "hi"
        case "id": "id"
        case "nl": "nl"
        case "pl": "pl"
        case "uk": "uk"
        case "sv": "sv"
        case "ms": "ms"
        case "he": "he"
        case "el": "el"
        case "cs": "cs"
        case "da": "da"
        case "fi": "fi"
        case "nb": "nb"
        case "ro": "ro"
        case "hu": "hu"
        case "fa": "fa"
        case "bn": "bn"
        case "ta": "ta"
        case "ur": "ur"
        default: identifierPTRValue.rawValue
        }
    }
}

enum TransliterationPTRHelper {
    static func transliteratePTRValue(_ textPTRValue: String, languagePTRCode: String) -> String {
        guard !textPTRValue.isEmpty else { return "" }
        guard let latinPTRValue = textPTRValue.applyingTransform(.toLatin, reverse: false) else { return "" }
        let strippedPTRValue = latinPTRValue
            .applyingTransform(.stripDiacritics, reverse: false) ?? latinPTRValue
        let normalizedPTRValue = strippedPTRValue
            .replacingOccurrences(of: "  ", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if normalizedPTRValue.caseInsensitiveCompare(textPTRValue) == .orderedSame { return "" }
        return normalizedPTRValue
    }

    static func needsPTRTransliteration(languagePTRCode: String) -> Bool {
        !["en", "es", "fr", "de", "it", "pt", "nl", "pl", "sv", "da", "fi", "nb", "ro", "hu", "tr", "id", "ms", "vi"].contains(languagePTRCode)
    }
}
