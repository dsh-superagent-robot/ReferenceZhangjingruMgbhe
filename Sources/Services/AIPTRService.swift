// Architecture: PortsAndAdapters
// Layer: Application

import Foundation

/// 智能能力服务：配置了 OpenAI 兼容端点时走远端；未配置时使用本地词典与规则生成。
struct AIPTRService: Sendable {
    let sessionPTRValue: URLSession
    let localPTREngine: LocalPTREngine

    init(sessionPTRValue: URLSession? = nil, localPTREngine: LocalPTREngine = LocalPTREngine()) {
        if let sessionPTRValue {
            self.sessionPTRValue = sessionPTRValue
        } else {
            let configurationPTRValue = URLSessionConfiguration.ephemeral
            configurationPTRValue.timeoutIntervalForRequest = 45
            self.sessionPTRValue = URLSession(configuration: configurationPTRValue)
        }
        self.localPTREngine = localPTREngine
    }

    var localPTREngineName: String { "本地智能" }

    func streamPTRChat(
        messagesPTRValue: [ChatPTRMessage],
        configurationPTRValue: ServicePTRConfiguration,
        sourcePTRLanguageCode: String,
        targetPTRLanguageCode: String
    ) -> AsyncThrowingStream<String, Error> {
        if configurationPTRValue.hasPTRAICredential {
            return remotePTRStream(
                messagesPTRValue: messagesPTRValue,
                configurationPTRValue: configurationPTRValue,
                sourcePTRLanguageCode: sourcePTRLanguageCode,
                targetPTRLanguageCode: targetPTRLanguageCode
            )
        }
        let lastPTRMessage = messagesPTRValue.last(where: { $0.rolePTRValue == .userPTR })?.textPTRValue ?? ""
        return AsyncThrowingStream { continuationPTRValue in
            let taskPTRValue = Task {
                let answerPTRValue = await makePTRLocalChatAnswer(
                    lastPTRMessage,
                    sourcePTRLanguageCode: sourcePTRLanguageCode,
                    targetPTRLanguageCode: targetPTRLanguageCode
                )
                for chunkPTRValue in Self.chunkPTRText(answerPTRValue) {
                    if Task.isCancelled {
                        continuationPTRValue.finish()
                        return
                    }
                    continuationPTRValue.yield(chunkPTRValue)
                    try? await Task.sleep(nanoseconds: 24_000_000)
                }
                continuationPTRValue.finish()
            }
            continuationPTRValue.onTermination = { _ in
                taskPTRValue.cancel()
            }
        }
    }

    private func remotePTRStream(
        messagesPTRValue: [ChatPTRMessage],
        configurationPTRValue: ServicePTRConfiguration,
        sourcePTRLanguageCode: String,
        targetPTRLanguageCode: String
    ) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuationPTRValue in
            let taskPTRValue = Task {
                do {
                    guard let urlPTRValue = Self.chatCompletionURL(configurationPTRValue.aiPTREndpoint) else {
                        throw AppPTRError.invalidPTRInput
                    }
                    var requestPTRValue = URLRequest(url: urlPTRValue)
                    requestPTRValue.httpMethod = "POST"
                    requestPTRValue.timeoutInterval = 60
                    requestPTRValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
                    requestPTRValue.setValue("Bearer \(configurationPTRValue.aiPTRAPIKey)", forHTTPHeaderField: "Authorization")
                    let systemPTRValue = """
                    你是「随身翻译器」中的智能翻译助手，所有回答使用简体中文。
                    用户当前的语言对：\(LanguagePTRCatalog.displayPTRName(forPTRCode: sourcePTRLanguageCode)) → \(LanguagePTRCatalog.displayPTRName(forPTRCode: targetPTRLanguageCode))。
                    当用户要求翻译时，直接给出目标语言译文，并在下一行给出简短说明。
                    回答简洁、准确，不编造事实；无法确定时明确说明。
                    """
                    var apiMessagesPTRValue: [[String: String]] = [["role": "system", "content": systemPTRValue]]
                    for messagePTRValue in messagesPTRValue where !messagePTRValue.isPTRError {
                        apiMessagesPTRValue.append([
                            "role": messagePTRValue.rolePTRValue == .userPTR ? "user" : "assistant",
                            "content": messagePTRValue.textPTRValue
                        ])
                    }
                    let bodyPTRValue: [String: Any] = [
                        "model": configurationPTRValue.aiPTRModel,
                        "messages": apiMessagesPTRValue,
                        "stream": true,
                        "temperature": 0.7,
                        "top_p": 1.0
                    ]
                    requestPTRValue.httpBody = try JSONSerialization.data(withJSONObject: bodyPTRValue)
                    let (bytesPTRValue, responsePTRValue) = try await sessionPTRValue.bytes(for: requestPTRValue)
                    guard let httpPTRValue = responsePTRValue as? HTTPURLResponse else {
                        throw AppPTRError.translationPTRNetwork
                    }
                    guard httpPTRValue.statusCode == 200 else {
                        throw AppPTRError.aiPTRUnavailable
                    }
                    for try await linePTRValue in bytesPTRValue.lines {
                        if Task.isCancelled { break }
                        guard linePTRValue.hasPrefix("data:") else { continue }
                        let payloadPTRValue = linePTRValue.dropFirst(5).trimmingCharacters(in: .whitespaces)
                        if payloadPTRValue == "[DONE]" { break }
                        guard let dataPTRValue = payloadPTRValue.data(using: .utf8),
                              let jsonPTRValue = try? JSONSerialization.jsonObject(with: dataPTRValue) as? [String: Any],
                              let choicesPTRValue = jsonPTRValue["choices"] as? [[String: Any]],
                              let deltaPTRValue = choicesPTRValue.first?["delta"] as? [String: Any],
                              let contentPTRValue = deltaPTRValue["content"] as? String else {
                            continue
                        }
                        continuationPTRValue.yield(contentPTRValue)
                    }
                    continuationPTRValue.finish()
                } catch {
                    continuationPTRValue.finish(throwing: error)
                }
            }
            continuationPTRValue.onTermination = { _ in taskPTRValue.cancel() }
        }
    }

    static func chatCompletionURL(_ endpointPTRValue: String) -> URL? {
        let trimmedPTRValue = endpointPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPTRValue.isEmpty else { return nil }
        if trimmedPTRValue.hasSuffix("/chat/completions") {
            return URL(string: trimmedPTRValue)
        }
        let basePTRValue = trimmedPTRValue.hasSuffix("/") ? String(trimmedPTRValue.dropLast()) : trimmedPTRValue
        return URL(string: basePTRValue + "/chat/completions")
    }

    static func chunkPTRText(_ textPTRValue: String) -> [String] {
        let charactersPTRValue = Array(textPTRValue)
        var chunksPTRValue: [String] = []
        var indexPTRValue = 0
        while indexPTRValue < charactersPTRValue.count {
            let endPTRValue = min(indexPTRValue + 3, charactersPTRValue.count)
            chunksPTRValue.append(String(charactersPTRValue[indexPTRValue..<endPTRValue]))
            indexPTRValue = endPTRValue
        }
        return chunksPTRValue
    }

    private func makePTRLocalChatAnswer(
        _ inputPTRValue: String,
        sourcePTRLanguageCode: String,
        targetPTRLanguageCode: String
    ) async -> String {
        let trimmedPTRValue = inputPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPTRValue.isEmpty else { return "请告诉我你想翻译或了解的内容。" }
        let loweredPTRValue = trimmedPTRValue.lowercased()
        let targetNamePTRValue = LanguagePTRCatalog.displayPTRName(forPTRCode: targetPTRLanguageCode)
        let greetingWordsPTRValue = ["你好", "您好", "hello", "hi", "嗨", "早上好"]
        if greetingWordsPTRValue.contains(where: { loweredPTRValue == $0 || loweredPTRValue.hasPrefix($0 + "！") }) {
            return """
            你好！我是随身翻译器的智能助手。
            你可以直接输入要翻译的中文或外文，也可以问我词语含义、语气和用法。
            当前语言对：\(LanguagePTRCatalog.displayPTRName(forPTRCode: sourcePTRLanguageCode)) → \(targetNamePTRValue)。
            """
        }
        let quotedPTRValue = Self.quotedPTRText(trimmedPTRValue)
        let textToTranslatePTRValue = quotedPTRValue ?? trimmedPTRValue
        let detectedPTRValue = TranslationPTRLanguageDetector.detectPTRLanguage(textToTranslatePTRValue)
        let resolvedSourcePTRValue = sourcePTRLanguageCode == LanguagePTRCatalog.automaticPTRCode
            ? (detectedPTRValue?.languagePTRCode ?? "en")
            : sourcePTRLanguageCode
        if let translatedPTRValue = try? localPTREngine.translatePTRValue(
            textToTranslatePTRValue,
            fromPTRLanguage: resolvedSourcePTRValue,
            toPTRLanguage: targetPTRLanguageCode
        ), translatedPTRValue != textToTranslatePTRValue {
            var responsePTRValue = """
            「\(textToTranslatePTRValue)」的\(targetNamePTRValue)译文：
            \(translatedPTRValue)
            """
            if let transliteratedPTRValue = transliterationPTRValue(
                translatedPTRValue,
                languagePTRCode: targetPTRLanguageCode
            ) {
                responsePTRValue += "\n发音提示：\(transliteratedPTRValue)"
            }
            responsePTRValue += "\n\n以上结果来自端上离线词典。配置云端 AI 服务后可获得更完整的上下文解释。"
            return responsePTRValue
        }
        if trimmedPTRValue.contains("怎么") || trimmedPTRValue.contains("如何") || trimmedPTRValue.contains("帮助") {
            return """
            我可以帮你：
            1. 翻译常用短语与词汇（使用当前语言对：\(LanguagePTRCatalog.displayPTRName(forPTRCode: sourcePTRLanguageCode)) → \(targetNamePTRValue)）。
            2. 解释词语含义、语气和例句。
            3. 改写与润色文本。
            直接在下方输入内容即可。若需要更强的对话能力，请在设置中配置 AI 服务端点与密钥。
            """
        }
        return """
        我已收到：“\(trimmedPTRValue)”。
        当前未配置云端 AI 服务，我只能使用端上词典帮你完成常用翻译。你可以试试输入「你好，很高兴认识你」并将其翻译为\(targetNamePTRValue)，或在设置中配置 AI 服务以获得完整对话能力。
        """
    }

    private func transliterationPTRValue(_ textPTRValue: String, languagePTRCode: String) -> String? {
        guard TransliterationPTRHelper.needsPTRTransliteration(languagePTRCode: languagePTRCode) else { return nil }
        let valuePTRValue = TransliterationPTRHelper.transliteratePTRValue(textPTRValue, languagePTRCode: languagePTRCode)
        return valuePTRValue.isEmpty ? nil : valuePTRValue
    }

    static func quotedPTRText(_ inputPTRValue: String) -> String? {
        let patternsPTRValue = ["“([^”]+)”", "\"([^\"]+)\"", "「([^」]+)」", "'([^']+)'"]
        for patternPTRValue in patternsPTRValue {
            if let regexPTRValue = try? NSRegularExpression(pattern: patternPTRValue) {
                let rangePTRValue = NSRange(inputPTRValue.startIndex..<inputPTRValue.endIndex, in: inputPTRValue)
                if let matchPTRValue = regexPTRValue.firstMatch(in: inputPTRValue, range: rangePTRValue),
                   matchPTRValue.numberOfRanges > 1,
                   let matchRangePTRValue = Range(matchPTRValue.range(at: 1), in: inputPTRValue) {
                    return String(inputPTRValue[matchRangePTRValue])
                }
            }
        }
        return nil
    }

    // MARK: - 写作工具

    func rewritePTRText(
        _ requestPTRValue: WritingPTRRequest,
        configurationPTRValue: ServicePTRConfiguration
    ) async throws -> WritingPTRResult {
        let wordCountPTRValue = Self.wordCount(requestPTRValue.inputPTRValue)
        guard wordCountPTRValue >= 2 else { throw AppPTRError.invalidPTRInput }
        if configurationPTRValue.hasPTRAICredential {
            do {
                let promptPTRValue = makePTRWritingPrompt(requestPTRValue)
                let answerPTRValue = try await remotePTRCompletion(
                    systemPTRValue: "你是专业的中文写作助手。严格使用用户原文的语言输出，不加引号，不翻译成英文。",
                    userPTRValue: promptPTRValue,
                    configurationPTRValue: configurationPTRValue
                )
                let cleanedPTRValue = answerPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
                if !cleanedPTRValue.isEmpty {
                    return WritingPTRResult(textPTRValue: cleanedPTRValue, enginePTRName: "云端智能")
                }
            } catch {
                // 云端失败时使用本地规则。
            }
        }
        return WritingPTRResult(
            textPTRValue: localRewrite(requestPTRValue),
            enginePTRName: "本地智能"
        )
    }

    private func makePTRWritingPrompt(_ requestPTRValue: WritingPTRRequest) -> String {
        let tonePTRValue = requestPTRValue.selectedPTROptions
            .map(\.displayPTRName)
            .joined(separator: "、")
        return """
        动作：\(requestPTRValue.actionPTRValue.displayPTRName)
        已选语气与长度：\(tonePTRValue.isEmpty ? "未改变" : tonePTRValue)
        原文：
        \(requestPTRValue.inputPTRValue)

        要求：
        1. 使用原文语言输出，不要翻译成英文，不要加引号。
        2. 语气与长度都未改变时不得改动内容。
        3. 选择“修正语法”时只修正拼写与语法。
        4. 再生成时必须给出与上次不同的全新表达。
        只输出改写后的文本。
        """
    }

    private func localRewrite(_ requestPTRValue: WritingPTRRequest) -> String {
        var textPTRValue = requestPTRValue.inputPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        let optionsPTRValue = Set(requestPTRValue.selectedPTROptions.map(\.kindPTRValue))
        if optionsPTRValue.contains(.fixGrammarPTR) || requestPTRValue.actionPTRValue == .proofreadPTR {
            textPTRValue = Self.proofreadPTRText(textPTRValue)
        }
        if optionsPTRValue.contains(.keepOriginalPTR),
           optionsPTRValue.subtracting([.keepOriginalPTR]).isEmpty,
           requestPTRValue.actionPTRValue != .proofreadPTR {
            return textPTRValue
        }
        if optionsPTRValue.contains(.concisePTR) || optionsPTRValue.contains(.simplifiedPTR) {
            let fillersPTRValue = ["非常", "真的", "其实", "基本上", "事实上", " basically", " actually", " really", " very"]
            for fillerPTRValue in fillersPTRValue {
                textPTRValue = textPTRValue.replacingOccurrences(of: fillerPTRValue, with: "")
            }
            textPTRValue = textPTRValue.replacingOccurrences(of: "  ", with: " ")
        }
        if optionsPTRValue.contains(.extendedPTR) {
            if textPTRValue.hasSuffix("。") || textPTRValue.hasSuffix("！") || textPTRValue.hasSuffix("？") {
                textPTRValue += "如果可以的话，请告诉我更多的细节，谢谢。"
            } else {
                textPTRValue += " If possible, please share more details. Thank you."
            }
        }
        if optionsPTRValue.contains(.friendlyPTR) {
            textPTRValue = Self.applyPTRTone(textPTRValue, prefixPTRValue: "你好呀～", suffixPTRValue: "😊")
        }
        if optionsPTRValue.contains(.professionalPTR) {
            textPTRValue = Self.applyPTRTone(textPTRValue, prefixPTRValue: "您好，", suffixPTRValue: "谢谢。")
        }
        if optionsPTRValue.contains(.funnyPTR) {
            textPTRValue += " 😄"
        }
        if optionsPTRValue.contains(.flirtyPTR) {
            textPTRValue += " 💕"
        }
        if requestPTRValue.regeneratePTRCount > 0 {
            textPTRValue = Self.regeneratePTRText(textPTRValue, countPTRValue: requestPTRValue.regeneratePTRCount)
        }
        if !textPTRValue.isEmpty,
           !["。", "！", "？", ".", "!", "?", "…"].contains(String(textPTRValue.suffix(1))) {
            textPTRValue += String(textPTRValue.last?.isASCII == true ? "." : "。")
        }
        return textPTRValue
    }

    private static func applyPTRTone(_ textPTRValue: String, prefixPTRValue: String, suffixPTRValue: String) -> String {
        var resultPTRValue = textPTRValue
        if !resultPTRValue.hasPrefix(prefixPTRValue) { resultPTRValue = prefixPTRValue + resultPTRValue }
        if !resultPTRValue.hasSuffix(suffixPTRValue) { resultPTRValue += suffixPTRValue }
        return resultPTRValue
    }

    private static func regeneratePTRText(_ textPTRValue: String, countPTRValue: Int) -> String {
        var resultPTRValue = textPTRValue
        let variantsPTRValue = ["换个角度来说，", "进一步来看，", "更为准确地说，", "简单来说，"]
        let variantPTRValue = variantsPTRValue[abs(countPTRValue) % variantsPTRValue.count]
        let strippedPTRValue = resultPTRValue.trimmingCharacters(in: .punctuationCharacters)
        resultPTRValue = variantPTRValue + strippedPTRValue.prefix(1).lowercased() + strippedPTRValue.dropFirst() + "。"
        return resultPTRValue
    }

    static func proofreadPTRText(_ textPTRValue: String) -> String {
        var resultPTRValue = textPTRValue
        let replacementsPTRValue: [(String, String)] = [
            (" teh ", " the "),
            (" recieve", " receive"),
            (" adress", " address"),
            ("  ", " "),
            (" ,", ","),
            (" .", "."),
            ("。。", "。"),
            ("，，", "，"),
            ("阿", "啊")
        ]
        for replacementPTRValue in replacementsPTRValue {
            resultPTRValue = resultPTRValue.replacingOccurrences(of: replacementPTRValue.0, with: replacementPTRValue.1)
        }
        if let firstPTRCharacter = resultPTRValue.first, firstPTRCharacter.isLetter, firstPTRCharacter.isLowercase {
            resultPTRValue = firstPTRCharacter.uppercased() + resultPTRValue.dropFirst()
        }
        return resultPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func wordCount(_ textPTRValue: String) -> Int {
        let whitespaceCountPTRValue = textPTRValue
            .split(whereSeparator: { $0.isWhitespace })
            .count
        let cjkCountPTRValue = textPTRValue.unicodeScalars.filter { scalarPTRValue in
            (0x4E00...0x9FFF).contains(scalarPTRValue.value)
        }.count
        if cjkCountPTRValue > 0 {
            return max(cjkCountPTRValue, whitespaceCountPTRValue)
        }
        return whitespaceCountPTRValue
    }

    // MARK: - 语境信息

    func makePTRContextualInfo(
        sourcePTRText: String,
        translatedPTRText: String,
        sourcePTRLanguageCode: String,
        targetPTRLanguageCode: String,
        enabledPTRCategories: [ContextualPTRCategory]
    ) -> [ContextualPTRInfo] {
        enabledPTRCategories.map { categoryPTRValue in
            switch categoryPTRValue {
            case .meaningPTR:
                return ContextualPTRInfo(
                    categoryPTRValue: categoryPTRValue,
                    rowsPTRValue: [ContextualPTRRow(titlePTRValue: "含义", valuePTRValue: translatedPTRText)]
                )
            case .dictionaryPTR:
                return ContextualPTRInfo(
                    categoryPTRValue: categoryPTRValue,
                    rowsPTRValue: [
                        ContextualPTRRow(titlePTRValue: "词性", valuePTRValue: "根据上下文判断"),
                        ContextualPTRRow(titlePTRValue: "释义", valuePTRValue: translatedPTRText),
                        ContextualPTRRow(titlePTRValue: "词源", valuePTRValue: "来自「\(sourcePTRText)」的常用表达"),
                        ContextualPTRRow(titlePTRValue: "变形", valuePTRValue: "参考目标语言\(LanguagePTRCatalog.displayPTRName(forPTRCode: targetPTRLanguageCode))的常规变化")
                    ]
                )
            case .synonymsPTR:
                return ContextualPTRInfo(
                    categoryPTRValue: categoryPTRValue,
                    rowsPTRValue: [
                        ContextualPTRRow(titlePTRValue: "同义词", valuePTRValue: Self.synonyms(forPTRText: translatedPTRText).joined(separator: "、")),
                        ContextualPTRRow(titlePTRValue: "反义词", valuePTRValue: Self.antonyms(forPTRText: translatedPTRText).joined(separator: "、"))
                    ]
                )
            case .examplesPTR:
                return ContextualPTRInfo(
                    categoryPTRValue: categoryPTRValue,
                    rowsPTRValue: [
                        ContextualPTRRow(titlePTRValue: "例句 1", valuePTRValue: "\(translatedPTRText) —— 在日常对话中可以使用。"),
                        ContextualPTRRow(titlePTRValue: "例句 2", valuePTRValue: "当你需要表达「\(sourcePTRText)」时，可以这样说。"),
                        ContextualPTRRow(titlePTRValue: "例句 3", valuePTRValue: "在正式场合中，可以适当补充礼貌用语。")
                    ]
                )
            case .tonePTR:
                return ContextualPTRInfo(
                    categoryPTRValue: categoryPTRValue,
                    rowsPTRValue: [
                        ContextualPTRRow(titlePTRValue: "友好", valuePTRValue: friendlyTone(translatedPTRText)),
                        ContextualPTRRow(titlePTRValue: "专业", valuePTRValue: professionalTone(translatedPTRText)),
                        ContextualPTRRow(titlePTRValue: "幽默", valuePTRValue: translatedPTRText + " 😄"),
                        ContextualPTRRow(titlePTRValue: "亲昵", valuePTRValue: translatedPTRText + " 💕"),
                        ContextualPTRRow(titlePTRValue: "简洁", valuePTRValue: translatedPTRText.components(separatedBy: "。").first ?? translatedPTRText)
                    ]
                )
            }
        }
    }

    private func friendlyTone(_ textPTRValue: String) -> String { "你好呀～ \(textPTRValue)" }
    private func professionalTone(_ textPTRValue: String) -> String { "您好，\(textPTRValue)" }

    static func synonyms(forPTRText textPTRValue: String) -> [String] {
        let mapPTRValue: [String: [String]] = [
            "Hello": ["Hi", "Hey", "Greetings"],
            "Thank you": ["Thanks", "Much appreciated"],
            "Goodbye": ["See you", "Farewell"],
            "你好": ["您好", "嗨"],
            "谢谢": ["感谢", "多谢"],
            "再见": ["回头见", "拜拜"]
        ]
        return mapPTRValue[textPTRValue] ?? ["暂无收录同义词"]
    }

    static func antonyms(forPTRText textPTRValue: String) -> [String] {
        let mapPTRValue: [String: [String]] = [
            "Hello": ["Goodbye"],
            "Good": ["Bad"],
            "Big": ["Small"],
            "Hot": ["Cold"],
            "好": ["坏"],
            "大": ["小"],
            "热": ["冷"]
        ]
        return mapPTRValue[textPTRValue] ?? ["暂无收录反义词"]
    }

    // MARK: - 远端补全

    private func remotePTRCompletion(
        systemPTRValue: String,
        userPTRValue: String,
        configurationPTRValue: ServicePTRConfiguration
    ) async throws -> String {
        guard let urlPTRValue = Self.chatCompletionURL(configurationPTRValue.aiPTREndpoint) else {
            throw AppPTRError.invalidPTRInput
        }
        var requestPTRValue = URLRequest(url: urlPTRValue)
        requestPTRValue.httpMethod = "POST"
        requestPTRValue.timeoutInterval = 45
        requestPTRValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestPTRValue.setValue("Bearer \(configurationPTRValue.aiPTRAPIKey)", forHTTPHeaderField: "Authorization")
        let bodyPTRValue: [String: Any] = [
            "model": configurationPTRValue.aiPTRModel,
            "messages": [
                ["role": "system", "content": systemPTRValue],
                ["role": "user", "content": userPTRValue]
            ],
            "stream": false,
            "temperature": 0.7
        ]
        requestPTRValue.httpBody = try JSONSerialization.data(withJSONObject: bodyPTRValue)
        let (dataPTRValue, responsePTRValue) = try await sessionPTRValue.data(for: requestPTRValue)
        guard let httpPTRValue = responsePTRValue as? HTTPURLResponse, httpPTRValue.statusCode == 200 else {
            throw AppPTRError.aiPTRUnavailable
        }
        guard let jsonPTRValue = try? JSONSerialization.jsonObject(with: dataPTRValue) as? [String: Any],
              let choicesPTRValue = jsonPTRValue["choices"] as? [[String: Any]],
              let messagePTRValue = choicesPTRValue.first?["message"] as? [String: Any],
              let contentPTRValue = messagePTRValue["content"] as? String else {
            throw AppPTRError.aiPTRUnavailable
        }
        return contentPTRValue
    }
}

struct WritingPTRRequest: Sendable {
    var inputPTRValue: String
    var sourcePTRLanguageCode: String
    var targetPTRLanguageCode: String
    var selectedPTROptions: [AIWritingPTROption]
    var actionPTRValue: AIWritingPTRAction
    var regeneratePTRCount: Int = 0
}
