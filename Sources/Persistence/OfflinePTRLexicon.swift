// Architecture: PortsAndAdapters
// Layer: Data

import Foundation

struct OfflinePTRLexicon: Sendable {
    struct EntryPTRValue: Decodable, Sendable {
        let sourcePTRValue: String
        let sourcePTRLanguage: String
        let targetPTRLanguage: String
        let targetPTRValue: String

        private enum CodingKeys: String, CodingKey {
            case sourcePTRValue = "source"
            case sourcePTRLanguage = "sourceLanguage"
            case targetPTRLanguage = "targetLanguage"
            case targetPTRValue = "target"
        }
    }

    private struct PayloadPTRValue: Decodable, Sendable {
        let versionPTRValue: Int
        let phrasesPTRValue: [EntryPTRValue]
        let wordsPTRValue: [EntryPTRValue]

        private enum CodingKeys: String, CodingKey {
            case versionPTRValue = "version"
            case phrasesPTRValue = "phrases"
            case wordsPTRValue = "words"
        }
    }

    static let sharedPTRValue: OfflinePTRLexicon = {
        guard let urlPTRValue = Bundle.main.url(forResource: "OfflinePTRLexicon", withExtension: "json"),
              let dataPTRValue = try? Data(contentsOf: urlPTRValue),
              let payloadPTRValue = try? JSONDecoder().decode(PayloadPTRValue.self, from: dataPTRValue) else {
            return OfflinePTRLexicon(phrasesPTRValue: [], wordsPTRValue: [])
        }
        return OfflinePTRLexicon(
            phrasesPTRValue: payloadPTRValue.phrasesPTRValue,
            wordsPTRValue: payloadPTRValue.wordsPTRValue
        )
    }()

    private let phrasePTRIndex: [String: String]
    private let wordPTRIndex: [String: String]
    private let reverseWordPTRIndex: [String: String]
    let supportedPTRSourceLanguages: Set<String>

    init(phrasesPTRValue: [EntryPTRValue], wordsPTRValue: [EntryPTRValue]) {
        var phrasesPTRDictionary: [String: String] = [:]
        var wordsPTRDictionary: [String: String] = [:]
        for entryPTRValue in phrasesPTRValue {
            let keyPTRValue = Self.keyPTRValue(
                entryPTRValue.sourcePTRLanguage,
                entryPTRValue.targetPTRLanguage,
                entryPTRValue.sourcePTRValue
            )
            phrasesPTRDictionary[keyPTRValue] = entryPTRValue.targetPTRValue
            let reverseKeyPTRValue = Self.keyPTRValue(
                entryPTRValue.targetPTRLanguage,
                entryPTRValue.sourcePTRLanguage,
                entryPTRValue.targetPTRValue
            )
            if phrasesPTRDictionary[reverseKeyPTRValue] == nil {
                phrasesPTRDictionary[reverseKeyPTRValue] = entryPTRValue.sourcePTRValue
            }
            let wordKeyPTRValue = Self.keyPTRValue(
                entryPTRValue.sourcePTRLanguage,
                entryPTRValue.targetPTRLanguage,
                entryPTRValue.sourcePTRValue
            )
            wordsPTRDictionary[wordKeyPTRValue] = entryPTRValue.targetPTRValue
            let reverseWordKeyPTRValue = Self.keyPTRValue(
                entryPTRValue.targetPTRLanguage,
                entryPTRValue.sourcePTRLanguage,
                entryPTRValue.targetPTRValue
            )
            if wordsPTRDictionary[reverseWordKeyPTRValue] == nil {
                wordsPTRDictionary[reverseWordKeyPTRValue] = entryPTRValue.sourcePTRValue
            }
        }
        for wordEntryPTRValue in wordsPTRValue {
            let keyPTRValue = Self.keyPTRValue(
                wordEntryPTRValue.sourcePTRLanguage,
                wordEntryPTRValue.targetPTRLanguage,
                wordEntryPTRValue.sourcePTRValue
            )
            wordsPTRDictionary[keyPTRValue] = wordEntryPTRValue.targetPTRValue
            let reverseKeyPTRValue = Self.keyPTRValue(
                wordEntryPTRValue.targetPTRLanguage,
                wordEntryPTRValue.sourcePTRLanguage,
                wordEntryPTRValue.targetPTRValue
            )
            if wordsPTRDictionary[reverseKeyPTRValue] == nil {
                wordsPTRDictionary[reverseKeyPTRValue] = wordEntryPTRValue.sourcePTRValue
            }
        }
        self.phrasePTRIndex = phrasesPTRDictionary
        self.wordPTRIndex = wordsPTRDictionary
        var reversePTRDictionary: [String: String] = [:]
        for (keyPTRValue, valuePTRValue) in wordsPTRDictionary {
            let partsPTRValue = keyPTRValue.split(separator: "\u{1F}", maxSplits: 2)
            guard partsPTRValue.count == 3,
                  partsPTRValue[0] == "en" || partsPTRValue[0] == "zh-Hans" else { continue }
            let reverseKeyPTRValue = "\(partsPTRValue[1])\u{1F}\(partsPTRValue[0])\u{1F}\(Self.normalizePTRValue(valuePTRValue))"
            reversePTRDictionary[reverseKeyPTRValue] = String(partsPTRValue[2])
        }
        self.reverseWordPTRIndex = reversePTRDictionary
        var languagePTRSet: Set<String> = []
        for entryPTRValue in phrasesPTRValue + wordsPTRValue {
            languagePTRSet.insert(entryPTRValue.sourcePTRLanguage)
            languagePTRSet.insert(entryPTRValue.targetPTRLanguage)
        }
        self.supportedPTRSourceLanguages = languagePTRSet
    }

    static func normalizePTRValue(_ inputPTRValue: String) -> String {
        let filteredPTRValue = inputPTRValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .components(separatedBy: CharacterSet.punctuationCharacters
                .union(.whitespacesAndNewlines)
                .union(.symbols))
            .joined()
        return filteredPTRValue
    }

    static func keyPTRValue(_ sourcePTRLanguage: String, _ targetPTRLanguage: String, _ textPTRValue: String) -> String {
        "\(sourcePTRLanguage)\u{1F}\(targetPTRLanguage)\u{1F}\(normalizePTRValue(textPTRValue))"
    }

    func phrasePTRValue(fromPTRLanguage: String, toPTRLanguage: String, textPTRValue: String) -> String? {
        phrasePTRIndex[Self.keyPTRValue(fromPTRLanguage, toPTRLanguage, textPTRValue)]
    }

    func wordPTRValue(fromPTRLanguage: String, toPTRLanguage: String, textPTRValue: String) -> String? {
        wordPTRIndex[Self.keyPTRValue(fromPTRLanguage, toPTRLanguage, textPTRValue)]
    }

    func reverseWordPTRValue(fromPTRLanguage: String, toPTRLanguage: String, textPTRValue: String) -> String? {
        reverseWordPTRIndex[Self.keyPTRValue(fromPTRLanguage, toPTRLanguage, textPTRValue)]
    }

    func supportsPTR(_ sourcePTRLanguage: String, _ targetPTRLanguage: String) -> Bool {
        supportedPTRSourceLanguages.contains(sourcePTRLanguage) && supportedPTRSourceLanguages.contains(targetPTRLanguage)
    }
}
