// Architecture: PortsAndAdapters
// Layer: Data

import Foundation

/// 端上离线词典引擎。覆盖常用短语与词汇，按直接命中 → 英语枢轴 → 逐词映射的顺序解析。
struct LocalPTREngine: Sendable {
    let lexiconPTRValue: OfflinePTRLexicon

    init(lexiconPTRValue: OfflinePTRLexicon = .sharedPTRValue) {
        self.lexiconPTRValue = lexiconPTRValue
    }

    func translatePTRValue(
        _ textPTRValue: String,
        fromPTRLanguage: String,
        toPTRLanguage: String
    ) throws -> String {
        let trimmedPTRValue = textPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPTRValue.isEmpty else { throw AppPTRError.emptyPTRTitle }
        if fromPTRLanguage == toPTRLanguage { return trimmedPTRValue }
        if let directPTRValue = lexiconPTRValue.phrasePTRValue(
            fromPTRLanguage: fromPTRLanguage,
            toPTRLanguage: toPTRLanguage,
            textPTRValue: trimmedPTRValue
        ) {
            return directPTRValue
        }
        if fromPTRLanguage != "en", toPTRLanguage != "en" {
            if let intermediatePTRValue = try? translatePTRValue(trimmedPTRValue, fromPTRLanguage: fromPTRLanguage, toPTRLanguage: "en"),
               let finalPTRValue = lexiconPTRValue.phrasePTRValue(
                   fromPTRLanguage: "en",
                   toPTRLanguage: toPTRLanguage,
                   textPTRValue: intermediatePTRValue
               ) {
                return finalPTRValue
            }
        }
        if fromPTRLanguage == "en", toPTRLanguage == "zh-Hans" {
            if let wordPTRValue = translatePTREnglishWordsToChinese(trimmedPTRValue) { return wordPTRValue }
        }
        if fromPTRLanguage == "zh-Hans", toPTRLanguage == "en" {
            if let wordPTRValue = translatePTRChineseWordsToEnglish(trimmedPTRValue) { return wordPTRValue }
        }
        if fromPTRLanguage != "en", toPTRLanguage != "en",
           let intermediatePTRValue = try? translatePTRValue(trimmedPTRValue, fromPTRLanguage: fromPTRLanguage, toPTRLanguage: "en"),
           let finalPTRValue = lexiconPTRValue.phrasePTRValue(
               fromPTRLanguage: "en",
               toPTRLanguage: toPTRLanguage,
               textPTRValue: intermediatePTRValue
           ) {
            return finalPTRValue
        }
        throw AppPTRError.unsupportedPTRContent
    }

    /// 多行文本逐行翻译，用于相机 OCR 结果等场景。
    func translatePTRLines(
        _ textPTRValue: String,
        fromPTRLanguage: String,
        toPTRLanguage: String
    ) throws -> String {
        let linesPTRValue = textPTRValue
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard linesPTRValue.count > 1 else { throw AppPTRError.unsupportedPTRContent }
        var translatedPTRLines: [String] = []
        for linePTRValue in linesPTRValue {
            if let translatedPTRLine = try? translatePTRValue(
                linePTRValue,
                fromPTRLanguage: fromPTRLanguage,
                toPTRLanguage: toPTRLanguage
            ) {
                translatedPTRLines.append(translatedPTRLine)
            }
        }
        guard !translatedPTRLines.isEmpty else { throw AppPTRError.unsupportedPTRContent }
        return translatedPTRLines.joined(separator: "\n")
    }

    private func translatePTREnglishWordsToChinese(_ textPTRValue: String) -> String? {
        let tokensPTRValue = textPTRValue.split(whereSeparator: { $0.isWhitespace })
        guard !tokensPTRValue.isEmpty else { return nil }
        var outputPTRValue: [String] = []
        for tokenPTRValue in tokensPTRValue {
            let normalizedPTRValue = OfflinePTRLexicon.normalizePTRValue(String(tokenPTRValue))
            guard !normalizedPTRValue.isEmpty else { continue }
            guard let translatedPTRValue = lexiconPTRValue.wordPTRValue(
                fromPTRLanguage: "en",
                toPTRLanguage: "zh-Hans",
                textPTRValue: normalizedPTRValue
            ) else {
                return nil
            }
            outputPTRValue.append(translatedPTRValue)
        }
        return outputPTRValue.isEmpty ? nil : outputPTRValue.joined()
    }

    private func translatePTRChineseWordsToEnglish(_ textPTRValue: String) -> String? {
        let charactersPTRValue = Array(textPTRValue)
        var indexPTRValue = 0
        var outputPTRValue: [String] = []
        while indexPTRValue < charactersPTRValue.count {
            var matchedPTRValue: String?
            var consumedPTRCount = 0
            let maxLengthPTRValue = min(8, charactersPTRValue.count - indexPTRValue)
            for lengthPTRValue in stride(from: maxLengthPTRValue, through: 1, by: -1) {
                let candidatePTRValue = String(charactersPTRValue[indexPTRValue..<(indexPTRValue + lengthPTRValue)])
                if let translatedPTRValue = lexiconPTRValue.wordPTRValue(
                    fromPTRLanguage: "zh-Hans",
                    toPTRLanguage: "en",
                    textPTRValue: candidatePTRValue
                ) {
                    matchedPTRValue = translatedPTRValue
                    consumedPTRCount = lengthPTRValue
                    break
                }
            }
            if let matchedPTRValue {
                outputPTRValue.append(matchedPTRValue)
                indexPTRValue += consumedPTRCount
            } else {
                let characterPTRValue = charactersPTRValue[indexPTRValue]
                if characterPTRValue.isWhitespace || characterPTRValue.isPunctuation {
                    indexPTRValue += 1
                    continue
                }
                return nil
            }
        }
        return outputPTRValue.isEmpty ? nil : outputPTRValue.joined(separator: " ")
    }
}
