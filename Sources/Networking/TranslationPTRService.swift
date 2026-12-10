// Architecture: PortsAndAdapters
// Layer: Application

import Foundation

/// 翻译引擎调度：优先端上词典，必要时走已配置的云端服务，长文本分片顺序执行。
struct TranslationPTRService: Sendable {
    let localPTREngine: LocalPTREngine
    let cloudPTRTranslation: CloudPTRTranslation

    init(
        localPTREngine: LocalPTREngine = LocalPTREngine(),
        cloudPTRTranslation: CloudPTRTranslation = CloudPTRTranslation()
    ) {
        self.localPTREngine = localPTREngine
        self.cloudPTRTranslation = cloudPTRTranslation
    }

    func translatePTRRequest(
        _ requestPTRValue: TranslationPTRRequest,
        configurationPTRValue: ServicePTRConfiguration
    ) async throws -> TranslationPTRResponse {
        let trimmedPTRValue = requestPTRValue.textPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPTRValue.isEmpty else { throw AppPTRError.emptyPTRTitle }

        var detectedPTRLanguageCode = requestPTRValue.sourcePTRLanguageCode
        if detectedPTRLanguageCode == LanguagePTRCatalog.automaticPTRCode {
            guard let detectedPTRValue = TranslationPTRLanguageDetector.detectPTRLanguage(trimmedPTRValue) else {
                throw AppPTRError.languagePTRNotDetected
            }
            detectedPTRLanguageCode = detectedPTRValue.languagePTRCode
        }
        guard let targetPTRLanguage = LanguagePTRCatalog.languagePTR(forPTRCode: requestPTRValue.targetPTRLanguageCode) else {
            throw AppPTRError.unsupportedPTRLanguage
        }
        let sourcePTRLanguage = LanguagePTRCatalog.languagePTR(forPTRCode: detectedPTRLanguageCode)
            ?? LanguagePTRValue(
                codePTRValue: detectedPTRLanguageCode,
                namePTRChinese: detectedPTRLanguageCode,
                namePTREnglish: detectedPTRLanguageCode,
                localePTRIdentifier: detectedPTRLanguageCode,
                codePTRGoogle: detectedPTRLanguageCode,
                codePTRMicrosoft: detectedPTRLanguageCode,
                supportsPTROffline: false
            )
        guard sourcePTRLanguage.codePTRValue != targetPTRLanguage.codePTRValue else {
            throw AppPTRError.invalidPTRInput
        }

        let chunksPTRValue = splitPTRText(trimmedPTRValue)
        var translatedPTRChunks: [String] = []
        var enginePTRName = "离线词典"
        for chunkPTRValue in chunksPTRValue {
            let resultPTRValue = try await translatePTRChunk(
                chunkPTRValue,
                sourcePTRValue: sourcePTRLanguage,
                targetPTRValue: targetPTRLanguage,
                requestPTRValue: requestPTRValue,
                configurationPTRValue: configurationPTRValue
            )
            translatedPTRChunks.append(resultPTRValue.text)
            enginePTRName = resultPTRValue.engine
        }
        let translatedPTRText = translatedPTRChunks.joined(separator: "\n")
        guard !translatedPTRText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw AppPTRError.emptyPTRTranslation
        }
        let transliterationPTRValue: String
        if requestPTRValue.wantsPTRTransliteration,
           TransliterationPTRHelper.needsPTRTransliteration(languagePTRCode: targetPTRLanguage.codePTRValue) {
            transliterationPTRValue = TransliterationPTRHelper.transliteratePTRValue(
                translatedPTRText,
                languagePTRCode: targetPTRLanguage.codePTRValue
            )
        } else {
            transliterationPTRValue = ""
        }
        return TranslationPTRResponse(
            translatedPTRText: translatedPTRText,
            transliteratedPTRText: transliterationPTRValue,
            detectedPTRLanguageCode: sourcePTRLanguage.codePTRValue,
            enginePTRName: enginePTRName
        )
    }

    private func translatePTRChunk(
        _ textPTRValue: String,
        sourcePTRValue: LanguagePTRValue,
        targetPTRValue: LanguagePTRValue,
        requestPTRValue: TranslationPTRRequest,
        configurationPTRValue: ServicePTRConfiguration
    ) async throws -> (text: String, engine: String) {
        let preferOfflinePTRValue = requestPTRValue.preferPTROffline
            || requestPTRValue.modelPTRValue == "离线词典"
            || !configurationPTRValue.preferPTRCloudTranslation
        if preferOfflinePTRValue {
            do {
                let localPTRValue = try localPTREngine.translatePTRValue(
                    textPTRValue,
                    fromPTRLanguage: sourcePTRValue.codePTRValue,
                    toPTRLanguage: targetPTRValue.codePTRValue
                )
                return (localPTRValue, "离线词典")
            } catch AppPTRError.unsupportedPTRContent {
                if let linesResultPTRValue = try? localPTREngine.translatePTRLines(
                    textPTRValue,
                    fromPTRLanguage: sourcePTRValue.codePTRValue,
                    toPTRLanguage: targetPTRValue.codePTRValue
                ) {
                    return (linesResultPTRValue, "离线词典")
                }
                guard configurationPTRValue.hasPTRGoogleCredential || configurationPTRValue.hasPTRMicrosoftCredential else {
                    throw AppPTRError.unsupportedPTRContent
                }
                let cloudPTRValue = try await cloudPTRTranslation.translatePTRValue(
                    textPTRValue,
                    sourcePTRLanguage: sourcePTRValue,
                    targetPTRLanguage: targetPTRValue,
                    configurationPTRValue: configurationPTRValue
                )
                return (cloudPTRValue, "云端翻译")
            }
        }
        do {
            let cloudPTRValue = try await withPTRTranslationTimeout {
                try await cloudPTRTranslation.translatePTRValue(
                    textPTRValue,
                    sourcePTRLanguage: sourcePTRValue,
                    targetPTRLanguage: targetPTRValue,
                    configurationPTRValue: configurationPTRValue
                )
            }
            return (cloudPTRValue, "云端翻译")
        } catch {
            if let localPTRValue = try? localPTREngine.translatePTRValue(
                textPTRValue,
                fromPTRLanguage: sourcePTRValue.codePTRValue,
                toPTRLanguage: targetPTRValue.codePTRValue
            ) {
                return (localPTRValue, "离线词典")
            }
            if let linesResultPTRValue = try? localPTREngine.translatePTRLines(
                textPTRValue,
                fromPTRLanguage: sourcePTRValue.codePTRValue,
                toPTRLanguage: targetPTRValue.codePTRValue
            ) {
                return (linesResultPTRValue, "离线词典")
            }
            throw error
        }
    }

    private func withPTRTranslationTimeout(
        _ operationPTRValue: @escaping @Sendable () async throws -> String
    ) async throws -> String {
        try await withThrowingTaskGroup(of: String.self) { groupPTRValue in
            groupPTRValue.addTask { try await operationPTRValue() }
            groupPTRValue.addTask {
                try await Task.sleep(nanoseconds: 30_000_000_000)
                throw AppPTRError.translationPTRTimeout
            }
            defer { groupPTRValue.cancelAll() }
            guard let resultPTRValue = try await groupPTRValue.next() else {
                throw AppPTRError.translationPTRTimeout
            }
            return resultPTRValue
        }
    }

    /// 源文达到 1501 个字符时按句分片，每片以换行连接。
    func splitPTRText(_ textPTRValue: String) -> [String] {
        guard textPTRValue.count >= 1501 else { return [textPTRValue] }
        var sentencesPTRValue: [String] = []
        textPTRValue.enumerateSubstrings(
            in: textPTRValue.startIndex..<textPTRValue.endIndex,
            options: [.bySentences, .substringNotRequired]
        ) { _, rangePTRValue, _, _ in
            sentencesPTRValue.append(String(textPTRValue[rangePTRValue]))
        }
        if sentencesPTRValue.isEmpty { sentencesPTRValue = [textPTRValue] }
        var chunksPTRValue: [String] = []
        var currentPTRValue = ""
        for sentencePTRValue in sentencesPTRValue {
            if sentencePTRValue.count > 1_500 {
                if !currentPTRValue.isEmpty {
                    chunksPTRValue.append(currentPTRValue)
                    currentPTRValue = ""
                }
                var remainingPTRValue = sentencePTRValue
                while !remainingPTRValue.isEmpty {
                    let prefixPTRValue = String(remainingPTRValue.prefix(1_500))
                    chunksPTRValue.append(prefixPTRValue)
                    remainingPTRValue = String(remainingPTRValue.dropFirst(prefixPTRValue.count))
                }
                continue
            }
            if currentPTRValue.count + sentencePTRValue.count > 1_500 {
                chunksPTRValue.append(currentPTRValue)
                currentPTRValue = sentencePTRValue
            } else {
                currentPTRValue += sentencePTRValue
            }
        }
        if !currentPTRValue.isEmpty { chunksPTRValue.append(currentPTRValue) }
        return chunksPTRValue.isEmpty ? [textPTRValue] : chunksPTRValue
    }
}
