// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI
import UIKit

@MainActor
final class TranslationPTRScreenModel: ObservableObject {
    @Published var inputPTRValue = ""
    @Published var resultPTRValue: TranslationPTRResponse?
    @Published var statePTRValue: TranslationPTRState = .emptyPTR
    @Published var errorPTRMessage: String?
    @Published var detectedPTRLanguageCode = ""
    @Published var contextualPTRInfos: [ContextualPTRInfo] = []
    @Published var selectedPTRContextualInfo: ContextualPTRInfo?
    @Published var alternativePTRText: String?
    @Published var isPTRFavorite = false
    @Published var recordPTRIdentifier: UUID?
    @Published var feedbackPTRValue: Int?
    @Published var isPTRCopying = false
    @Published var isPTRAutoTranslating = false

    private var taskPTRValue: Task<Void, Never>?

    var hasPTRResult: Bool {
        resultPTRValue != nil
    }

    var characterPTRCount: Int {
        inputPTRValue.count
    }

    func translatePTR(
        settingsPTRValue: AppPTRSettings,
        servicePTRValue: TranslationPTRService,
        recordsPTRValue: RecordsPTRStore,
        appModelPTRValue: AppPTRModel
    ) {
        let trimmedPTRValue = inputPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPTRValue.isEmpty else {
            statePTRValue = .emptyPTR
            errorPTRMessage = nil
            return
        }
        let sourceCodePTRValue = settingsPTRValue.sourcePTRLanguageCode
        let targetCodePTRValue = settingsPTRValue.targetPTRLanguageCode
        guard sourceCodePTRValue != targetCodePTRValue || sourceCodePTRValue == LanguagePTRCatalog.automaticPTRCode else {
            statePTRValue = .sourceAndTargetLanguagesAreEqualPTR
            errorPTRMessage = "源语言与目标语言相同，请选择不同的语言。"
            return
        }
        taskPTRValue?.cancel()
        statePTRValue = .translatingPTR
        errorPTRMessage = nil
        alternativePTRText = nil
        contextualPTRInfos = []
        taskPTRValue = Task {
            do {
                let requestPTRValue = TranslationPTRRequest(
                    textPTRValue: trimmedPTRValue,
                    sourcePTRLanguageCode: sourceCodePTRValue,
                    targetPTRLanguageCode: targetCodePTRValue,
                    preferPTROffline: settingsPTRValue.isPTROnDeviceTranslationEnabled,
                    modelPTRValue: settingsPTRValue.translationPTRModel,
                    wantsPTRTransliteration: settingsPTRValue.isPTRTransliterationEnabled
                        || settingsPTRValue.isPTRAITransliterationEnabled
                )
                let responsePTRValue = try await servicePTRValue.translatePTRRequest(
                    requestPTRValue,
                    configurationPTRValue: settingsPTRValue.servicePTRConfiguration
                )
                guard !Task.isCancelled else { return }
                resultPTRValue = responsePTRValue
                statePTRValue = .translatedPTR
                detectedPTRLanguageCode = responsePTRValue.detectedPTRLanguageCode
                feedbackPTRValue = nil
                selectedPTRContextualInfo = nil
                let resolvedTargetCodePTRValue = targetCodePTRValue
                let contextInfosPTRValue = contextualInfos(
                    sourcePTRValue: trimmedPTRValue,
                    targetPTRValue: responsePTRValue.translatedPTRText,
                    sourcePTRLanguageCode: responsePTRValue.detectedPTRLanguageCode,
                    targetPTRLanguageCode: resolvedTargetCodePTRValue,
                    settingsPTRValue: settingsPTRValue
                )
                contextualPTRInfos = contextInfosPTRValue
                let meaningPTRValue = contextInfosPTRValue
                    .first(where: { $0.categoryPTRValue == .meaningPTR })?
                    .rowsPTRValue.first?.valuePTRValue ?? ""
                if let savedPTRRecord = await recordsPTRValue.savePTRTranslation(
                    sourcePTRText: trimmedPTRValue,
                    targetPTRText: responsePTRValue.translatedPTRText,
                    sourcePTRLanguage: responsePTRValue.detectedPTRLanguageCode,
                    targetPTRLanguage: resolvedTargetCodePTRValue,
                    transliterationPTRValue: responsePTRValue.transliteratedPTRText,
                    meaningPTRValue: meaningPTRValue,
                    sourcePTRKind: "text",
                    enginePTRName: responsePTRValue.enginePTRName
                ) {
                    recordPTRIdentifier = savedPTRRecord.id
                    isPTRFavorite = savedPTRRecord.recordPTRIsFavorite
                }
            } catch {
                guard !Task.isCancelled else { return }
                statePTRValue = Self.statePTR(forPTRError: error)
                errorPTRMessage = error.localizedDescription
                resultPTRValue = nil
            }
        }
    }

    func cancelPTRTranslation() {
        taskPTRValue?.cancel()
        taskPTRValue = nil
        if statePTRValue == .translatingPTR || statePTRValue == .regeneratingTranslationPTR {
            statePTRValue = .writingPTR
        }
    }

    func clearPTR() {
        taskPTRValue?.cancel()
        inputPTRValue = ""
        resultPTRValue = nil
        statePTRValue = .emptyPTR
        errorPTRMessage = nil
        contextualPTRInfos = []
        alternativePTRText = nil
        recordPTRIdentifier = nil
        isPTRFavorite = false
        feedbackPTRValue = nil
    }

    func togglePTRFavorite(recordsPTRValue: RecordsPTRStore) async {
        guard let recordPTRIdentifier,
              let recordPTRValue = recordsPTRValue.recordPTR(forPTRIdentifier: recordPTRIdentifier) else {
            return
        }
        if await recordsPTRValue.favoritePTRRecord(recordPTRValue) {
            isPTRFavorite.toggle()
        }
    }

    func updatePTRRecordAfterAlternative(recordsPTRValue: RecordsPTRStore, textPTRValue: String) async {
        guard let recordPTRIdentifier,
              var recordPTRValue = recordsPTRValue.recordPTR(forPTRIdentifier: recordPTRIdentifier) else { return }
        recordPTRValue.recordPTRTargetText = textPTRValue
        recordPTRValue.recordPTRDateUpdated = Date()
        _ = await recordsPTRValue.applyPTRChange(.savePTRRecord(recordPTRValue))
    }

    func makePTRAlternative(settingsPTRValue: AppPTRSettings, appModelPTRValue: AppPTRModel) {
        guard let resultPTRValue else { return }
        if let alternativePTRValue = Self.alternativePTRTexts[resultPTRValue.translatedPTRText] {
            alternativePTRText = alternativePTRValue
            return
        }
        if settingsPTRValue.servicePTRConfiguration.hasPTRAICredential {
            alternativePTRText = resultPTRValue.translatedPTRText
            appModelPTRValue.showPTRBanner("云端 AI 服务已连接，但暂未返回新的译法，请稍后重试。")
        } else {
            appModelPTRValue.showPTRBanner("本地词典暂未收录其他译法，配置 AI 服务后可生成更多变体。", isErrorPTRValue: false)
        }
    }

    private func contextualInfos(
        sourcePTRValue: String,
        targetPTRValue: String,
        sourcePTRLanguageCode: String,
        targetPTRLanguageCode: String,
        settingsPTRValue: AppPTRSettings
    ) -> [ContextualPTRInfo] {
        guard settingsPTRValue.isPTRAIContextualizationEnabled else { return [] }
        let enabledPTRCategories = ContextualPTRCategory.allCases.filter(\.defaultPTREnabled)
        return AIPTRService().makePTRContextualInfo(
            sourcePTRText: sourcePTRValue,
            translatedPTRText: targetPTRValue,
            sourcePTRLanguageCode: sourcePTRLanguageCode,
            targetPTRLanguageCode: targetPTRLanguageCode,
            enabledPTRCategories: enabledPTRCategories
        )
    }

    private static func statePTR(forPTRError errorPTRValue: Error) -> TranslationPTRState {
        if let appErrorPTRValue = errorPTRValue as? AppPTRError {
            switch appErrorPTRValue {
            case .translationPTRTimeout: return .timeoutPTR
            case .emptyPTRTranslation: return .emptyTranslationPTR
            case .languagePTRNotDetected: return .failedPTR
            case .invalidPTRInput: return .sourceAndTargetLanguagesAreEqualPTR
            default: return .failedPTR
            }
        }
        return .failedPTR
    }

    private static let alternativePTRTexts: [String: String] = [
        "Hello": "Hi there",
        "Hello, nice to meet you": "Hi, it's a pleasure to meet you",
        "Thank you": "Thanks a lot",
        "Goodbye": "See you later",
        "I don't understand": "I'm not sure I follow",
        "I would like a cup of coffee": "Could I get a coffee, please?",
        "你好": "您好呀",
        "谢谢": "非常感谢",
        "再见": "回头见",
        "我不明白": "我还没有完全理解"
    ]
}

struct TranslationPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @EnvironmentObject private var speechPTRValue: SpeechPTRManager
    @EnvironmentObject private var networkPTRValue: NetworkPTRMonitor
    @Environment(\.ptrPalette) private var palettePTRValue
    @StateObject private var screenModelPTRValue = TranslationPTRScreenModel()
    @State private var confirmationPTRShown = false
    @FocusState private var inputPTRFocused: Bool

    private let suggestionsPTRValue = [
        "你好，很高兴认识你",
        "今天天气很好",
        "我想要一杯咖啡",
        "请问洗手间在哪里？",
        "这个多少钱？",
        "请说慢一点"
    ]

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "文本翻译", showsPTRMenu: true) {
                Button {
                    appModelPTRValue.writingPTRSeedText = screenModelPTRValue.inputPTRValue
                    appModelPTRValue.pushPTR(.writingPTR)
                } label: {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(palettePTRValue.colorPTR(.actionPurplePTR))
                        .frame(width: 36, height: 36)
                        .background(palettePTRValue.colorPTR(.actionPurplePTR).opacity(0.12))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.translate.writing")
                .accessibilityLabel("打开写作工具")
            }

            languageBarPTR

            ScrollView {
                VStack(spacing: 14) {
                    if !networkPTRValue.isPTROnline {
                        offlineCardPTR
                    }
                    if !screenModelPTRValue.hasPTRResult && screenModelPTRValue.inputPTRValue.isEmpty {
                        suggestionsSectionPTR
                    }
                    inputCardPTR
                    if let errorPTRMessage = screenModelPTRValue.errorPTRMessage {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundStyle(palettePTRValue.errorPTR)
                            Text(verbatim: errorPTRMessage)
                                .font(.system(size: 13))
                                .foregroundStyle(palettePTRValue.errorPTR)
                            Spacer()
                        }
                        .padding(12)
                        .background(palettePTRValue.errorPTR.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .padding(.horizontal, 16)
                    }
                    if screenModelPTRValue.hasPTRResult {
                        resultCardPTR
                    }
                    recentSectionPTR
                }
                .padding(.bottom, 18)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            bottomBarPTR
        }
        .ptrHideSystemNavigation()
        .onAppear {
            if appModelPTRValue.startSpeakingPTRValue {
                appModelPTRValue.startSpeakingPTRValue = false
                startPTRSpeaking()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .ptrInsertTranslationText)) { notificationPTRValue in
            if let textPTRValue = notificationPTRValue.userInfo?["text"] as? String {
                screenModelPTRValue.inputPTRValue = textPTRValue
            }
        }
        .onChange(of: speechPTRValue.transcriptPTRValue) { newPTRValue in
            guard speechPTRValue.isPTRRecording else { return }
            screenModelPTRValue.inputPTRValue = newPTRValue
        }
        .onChange(of: speechPTRValue.isPTRFinal) { newPTRValue in
            guard newPTRValue else { return }
            screenModelPTRValue.translatePTR(
                settingsPTRValue: settingsPTRValue,
                servicePTRValue: appModelPTRValue.translationPTRValue,
                recordsPTRValue: recordsPTRValue,
                appModelPTRValue: appModelPTRValue
            )
        }
        .onChange(of: speechPTRValue.errorPTRValue) { newPTRValue in
            if let newPTRValue {
                appModelPTRValue.showPTRBanner(newPTRValue, isErrorPTRValue: true)
                speechPTRValue.errorPTRValue = nil
            }
        }
        .sheet(item: $screenModelPTRValue.selectedPTRContextualInfo) { infoPTRValue in
            ContextualInfoPTRSheet(infoPTRValue: infoPTRValue)
                .environment(\.ptrPalette, palettePTRValue)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var languageBarPTR: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                Button {
                    appModelPTRValue.pushPTR(.languagePTR(isSource: true))
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "character.book.closed")
                            .font(.system(size: 13, weight: .semibold))
                        Text(verbatim: settingsPTRValue.sourcePTRLanguage.displayPTRName)
                            .font(.system(size: 15, weight: .semibold))
                            .lineLimit(1)
                    }
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(palettePTRValue.pureBackgroundPTR)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.translate.sourceLanguage")

                Button {
                    withAnimation(.snappy) { settingsPTRValue.swapPTRLanguages() }
                } label: {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .frame(width: 38, height: 38)
                        .background(palettePTRValue.actionPTR.opacity(0.12))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("交换语言")

                Button {
                    appModelPTRValue.pushPTR(.languagePTR(isSource: false))
                } label: {
                    HStack(spacing: 6) {
                        Text(verbatim: settingsPTRValue.targetPTRLanguage.displayPTRName)
                            .font(.system(size: 15, weight: .semibold))
                            .lineLimit(1)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                    .frame(maxWidth: .infinity)
                    .frame(height: 42)
                    .background(palettePTRValue.pureBackgroundPTR)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.translate.targetLanguage")
            }
            HStack {
                Button {
                    appModelPTRValue.isModelSheetPTRPresented = true
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "cpu")
                            .font(.system(size: 11))
                        Text(verbatim: settingsPTRValue.translationPTRModel)
                            .font(.system(size: 11, weight: .medium))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 9, weight: .semibold))
                    }
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.translate.model")
                Spacer()
                if screenModelPTRValue.hasPTRResult, let resultPTRValue = screenModelPTRValue.resultPTRValue {
                    Text(verbatim: "由 \(resultPTRValue.enginePTRName) 提供")
                        .font(.system(size: 10))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                }
            }
            .padding(.horizontal, 2)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
    }

    private var inputCardPTR: some View {
        PTRCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(verbatim: "原文")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    if screenModelPTRValue.statePTRValue == .translatingPTR {
                        ProgressView()
                            .controlSize(.mini)
                    }
                    Spacer()
                    if speechPTRValue.isPTRRecording {
                        HStack(spacing: 3) {
                            ForEach(0..<4, id: \.self) { indexPTRValue in
                                Capsule()
                                    .fill(palettePTRValue.actionPTR)
                                    .frame(width: 3, height: CGFloat(6 + (speechPTRValue.levelPTRValue * 18)) + CGFloat(indexPTRValue % 2) * 4)
                            }
                        }
                        .animation(.easeInOut(duration: 0.18), value: speechPTRValue.levelPTRValue)
                        Text(verbatim: "正在聆听…")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(palettePTRValue.actionPTR)
                    }
                    Text(verbatim: "\(screenModelPTRValue.characterPTRCount)/1501")
                        .font(.system(size: 11))
                        .foregroundStyle(
                            screenModelPTRValue.characterPTRCount > 1501
                                ? palettePTRValue.warningPTR
                                : palettePTRValue.colorPTR(.labelTertiaryPTR)
                        )
                }
                ZStack(alignment: .topLeading) {
                    if screenModelPTRValue.inputPTRValue.isEmpty {
                        Text(verbatim: "输入要翻译的内容…")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                            .padding(.top, 8)
                            .padding(.leading, 5)
                            .allowsHitTesting(false)
                    }
                    TextEditor(text: $screenModelPTRValue.inputPTRValue)
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 116, maxHeight: 210)
                        .focused($inputPTRFocused)
                        .accessibilityIdentifier("ptr.translation.input")
                        .onChange(of: screenModelPTRValue.inputPTRValue) { newPTRValue in
                            if newPTRValue.isEmpty {
                                screenModelPTRValue.statePTRValue = .emptyPTR
                            } else if screenModelPTRValue.statePTRValue == .emptyPTR {
                                screenModelPTRValue.statePTRValue = .writingPTR
                            }
                        }
                }
                HStack(spacing: 8) {
                    Button {
                        if speechPTRValue.isPTRRecording {
                            speechPTRValue.stopPTRRecognition()
                        } else {
                            startPTRSpeaking()
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: speechPTRValue.isPTRRecording ? "stop.fill" : "mic.fill")
                            Text(verbatim: speechPTRValue.isPTRRecording ? "停止" : "说话")
                                .font(.system(size: 12, weight: .medium))
                        }
                        .foregroundStyle(speechPTRValue.isPTRRecording ? Color.white : palettePTRValue.actionPTR)
                        .padding(.horizontal, 12)
                        .frame(height: 34)
                        .background(
                            speechPTRValue.isPTRRecording
                                ? palettePTRValue.colorPTR(.actionRedPTR)
                                : palettePTRValue.actionPTR.opacity(0.12)
                        )
                        .clipShape(Capsule(style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("ptr.translation.mic")
                    Button {
                        if let clipboardPTRValue = UIPasteboard.general.string, !clipboardPTRValue.isEmpty {
                            screenModelPTRValue.inputPTRValue = clipboardPTRValue
                        } else {
                            appModelPTRValue.showPTRBanner("剪贴板中没有可粘贴的文字。", isErrorPTRValue: false)
                        }
                    } label: {
                        Label("粘贴", systemImage: "doc.on.clipboard")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    if !screenModelPTRValue.inputPTRValue.isEmpty {
                        Button {
                            screenModelPTRValue.clearPTR()
                        } label: {
                            Label("清空", systemImage: "xmark.circle")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private var offlineCardPTR: some View {
        HStack(spacing: 12) {
            Image(systemName: "wifi.slash")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(palettePTRValue.warningPTR)
            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: "离线翻译")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Text(verbatim: "当前无网络，将使用已内置的离线词典。")
                    .font(.system(size: 11))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            }
            Spacer()
            Toggle("", isOn: $settingsPTRValue.isPTROnDeviceTranslationEnabled)
                .labelsHidden()
                .tint(palettePTRValue.actionPTR)
                .scaleEffect(0.85)
        }
        .padding(14)
        .background(palettePTRValue.warningPTR.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .padding(.horizontal, 16)
    }

    private var suggestionsSectionPTR: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(verbatim: "试试这样说")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                Spacer()
                if settingsPTRValue.shouldPTRShowSuggestions {
                    Button {
                        settingsPTRValue.shouldPTRShowSuggestions = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            if settingsPTRValue.shouldPTRShowSuggestions {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(suggestionsPTRValue, id: \.self) { suggestionPTRValue in
                            Button {
                                screenModelPTRValue.inputPTRValue = suggestionPTRValue
                                inputPTRFocused = false
                            } label: {
                                Text(verbatim: suggestionPTRValue)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                                    .padding(.horizontal, 12)
                                    .frame(height: 34)
                                    .background(palettePTRValue.pureBackgroundPTR)
                                    .clipShape(Capsule(style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                }
            }
        }
    }

    private var resultCardPTR: some View {
        PTRCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(verbatim: LanguagePTRCatalog.displayPTRName(forPTRCode: settingsPTRValue.targetPTRLanguageCode))
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(palettePTRValue.actionPTR.opacity(0.1))
                        .clipShape(Capsule())
                    if screenModelPTRValue.feedbackPTRValue != nil {
                        Image(systemName: "sparkles")
                            .font(.system(size: 11))
                            .foregroundStyle(palettePTRValue.colorPTR(.actionPurplePTR))
                    }
                    Spacer()
                    Button {
                        speakPTRResult()
                    } label: {
                        Image(systemName: "play.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(palettePTRValue.actionPTR)
                            .frame(width: 32, height: 32)
                            .background(palettePTRValue.actionPTR.opacity(0.1))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("朗读译文")
                }
                Text(verbatim: screenModelPTRValue.resultPTRValue?.translatedPTRText ?? "")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                    .textSelection(.enabled)
                    .accessibilityIdentifier("ptr.translation.result")
                if let transliterationPTRValue = screenModelPTRValue.resultPTRValue?.transliteratedPTRText,
                   !transliterationPTRValue.isEmpty {
                    Text(verbatim: transliterationPTRValue)
                        .font(.system(size: 13))
                        .italic()
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                }
                if !screenModelPTRValue.contextualPTRInfos.isEmpty {
                    VStack(spacing: 0) {
                        ForEach(screenModelPTRValue.contextualPTRInfos) { infoPTRValue in
                            Button {
                                screenModelPTRValue.selectedPTRContextualInfo = infoPTRValue
                            } label: {
                                HStack(spacing: 10) {
                                    Text(verbatim: infoPTRValue.categoryPTRValue.displayPTRName)
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(palettePTRValue.colorPTR(.actionPurplePTR))
                                        .frame(width: 92, alignment: .leading)
                                    Text(verbatim: infoPTRValue.rowsPTRValue.first?.valuePTRValue ?? "")
                                        .font(.system(size: 13))
                                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                                        .lineLimit(1)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                                }
                                .padding(.vertical, 9)
                            }
                            .buttonStyle(.plain)
                            if infoPTRValue.id != screenModelPTRValue.contextualPTRInfos.last?.id {
                                Divider().background(palettePTRValue.separatorPTR.opacity(0.6))
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                Button {
                    screenModelPTRValue.makePTRAlternative(
                        settingsPTRValue: settingsPTRValue,
                        appModelPTRValue: appModelPTRValue
                    )
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "wand.and.stars")
                        Text(verbatim: "显示其他译法")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(palettePTRValue.colorPTR(.actionPurplePTR))
                }
                .buttonStyle(.plain)
                if let alternativePTRText = screenModelPTRValue.alternativePTRText {
                    HStack(alignment: .top, spacing: 8) {
                        Text(verbatim: alternativePTRText)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                        Spacer()
                        Button {
                            screenModelPTRValue.alternativePTRText = nil
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(12)
                    .background(palettePTRValue.colorPTR(.actionPurplePTR).opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                Text(verbatim: "AI 生成内容可能不准确，请核对结果。")
                    .font(.system(size: 10))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                HStack(spacing: 20) {
                    Button {
                        screenModelPTRValue.feedbackPTRValue = 1
                    } label: {
                        Image(systemName: screenModelPTRValue.feedbackPTRValue == 1 ? "hand.thumbsup.fill" : "hand.thumbsup")
                            .foregroundStyle(screenModelPTRValue.feedbackPTRValue == 1
                                ? palettePTRValue.actionPTR
                                : palettePTRValue.colorPTR(.labelSecondaryPTR))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("译文有帮助")
                    Button {
                        screenModelPTRValue.feedbackPTRValue = -1
                    } label: {
                        Image(systemName: screenModelPTRValue.feedbackPTRValue == -1 ? "hand.thumbsdown.fill" : "hand.thumbsdown")
                            .foregroundStyle(screenModelPTRValue.feedbackPTRValue == -1
                                ? palettePTRValue.actionPTR
                                : palettePTRValue.colorPTR(.labelSecondaryPTR))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("译文需要改进")
                    Spacer()
                }
                .font(.system(size: 16))
                Divider().background(palettePTRValue.separatorPTR.opacity(0.6))
                HStack(spacing: 0) {
                    resultToolbarButtonPTR(iconPTRValue: "doc.on.doc", titlePTRValue: "复制") {
                        UIPasteboard.general.string = screenModelPTRValue.resultPTRValue?.translatedPTRText
                        appModelPTRValue.showPTRBanner("译文已复制")
                    }
                    resultToolbarButtonPTR(iconPTRValue: "arrow.up.left.and.arrow.down.right", titlePTRValue: "展开") {
                        guard let recordPTRIdentifier = screenModelPTRValue.recordPTRIdentifier else { return }
                        appModelPTRValue.pushPTR(.expandedPTR(recordPTRIdentifier))
                    }
                    resultToolbarButtonPTR(iconPTRValue: "square.and.arrow.up", titlePTRValue: "分享") {
                        let sourcePTRValue = screenModelPTRValue.inputPTRValue
                        let targetPTRValue = screenModelPTRValue.resultPTRValue?.translatedPTRText ?? ""
                        appModelPTRValue.presentPTRShare(["\(sourcePTRValue)\n\n\(targetPTRValue)"])
                    }
                    resultToolbarButtonPTR(
                        iconPTRValue: screenModelPTRValue.isPTRFavorite ? "star.fill" : "star",
                        titlePTRValue: screenModelPTRValue.isPTRFavorite ? "取消收藏" : "收藏"
                    ) {
                        Task { await screenModelPTRValue.togglePTRFavorite(recordsPTRValue: recordsPTRValue) }
                    }
                    resultToolbarButtonPTR(iconPTRValue: "ellipsis.circle", titlePTRValue: "更多") {
                        confirmationPTRShown = true
                    }
                }
                .confirmationDialog("更多操作", isPresented: $confirmationPTRShown, titleVisibility: .visible) {
                    Button("导出 PDF") {
                        exportPTRCurrentPDF()
                    }
                    Button("重新翻译") {
                        screenModelPTRValue.translatePTR(
                            settingsPTRValue: settingsPTRValue,
                            servicePTRValue: appModelPTRValue.translationPTRValue,
                            recordsPTRValue: recordsPTRValue,
                            appModelPTRValue: appModelPTRValue
                        )
                    }
                    Button("取消", role: .cancel) {}
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private func resultToolbarButtonPTR(
        iconPTRValue: String,
        titlePTRValue: String,
        actionPTRValue: @escaping () -> Void
    ) -> some View {
        Button(action: actionPTRValue) {
            VStack(spacing: 4) {
                Image(systemName: iconPTRValue)
                    .font(.system(size: 16, weight: .medium))
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var recentSectionPTR: some View {
        if screenModelPTRValue.hasPTRResult, !recordsPTRValue.historyPTRRecords.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(verbatim: "最近记录")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                    Spacer()
                    Button {
                        appModelPTRValue.navigatePTR(to: .historyPTR)
                    } label: {
                        Text(verbatim: "查看全部")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(palettePTRValue.actionPTR)
                    }
                    .buttonStyle(.plain)
                }
                ForEach(recordsPTRValue.historyPTRRecords.prefix(2)) { recordPTRValue in
                    Button {
                        appModelPTRValue.pushPTR(.readingPTR(recordPTRValue.id))
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(verbatim: recordPTRValue.recordPTRSourceText)
                                    .font(.system(size: 13, weight: .medium))
                                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                                    .lineLimit(1)
                                Text(verbatim: recordPTRValue.recordPTRTargetText)
                                    .font(.system(size: 12))
                                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                    .lineLimit(1)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 52)
                        .background(palettePTRValue.pureBackgroundPTR)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var bottomBarPTR: some View {
        VStack(spacing: 10) {
            HStack(spacing: 0) {
                bottomBarIconPTR(iconPTRValue: "camera", labelPTRValue: "相机") {
                    appModelPTRValue.navigatePTR(to: .cameraPTR)
                }
                bottomBarIconPTR(iconPTRValue: "xmark.circle", labelPTRValue: "清空") {
                    screenModelPTRValue.clearPTR()
                }
                bottomBarIconPTR(iconPTRValue: "doc.on.clipboard", labelPTRValue: "粘贴") {
                    if let clipboardPTRValue = UIPasteboard.general.string, !clipboardPTRValue.isEmpty {
                        screenModelPTRValue.inputPTRValue = clipboardPTRValue
                    }
                }
                bottomBarIconPTR(iconPTRValue: "ellipsis.circle", labelPTRValue: "更多") {
                    if screenModelPTRValue.hasPTRResult {
                        confirmationPTRShown = true
                    } else {
                        appModelPTRValue.pushPTR(.writingPTR)
                    }
                }
                bottomBarIconPTR(iconPTRValue: "play.fill", labelPTRValue: "朗读") {
                    speakPTRResult()
                }
            }
            .padding(.horizontal, 18)
            PTRPrimaryButton(
                titlePTRValue: screenModelPTRValue.statePTRValue == .translatingPTR ? "翻译中…" : "翻译",
                systemPTRImage: "arrow.right.circle.fill",
                isLoadingPTRValue: screenModelPTRValue.statePTRValue == .translatingPTR,
                isEnabledPTRValue: !screenModelPTRValue.inputPTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                actionPTRValue: {
                    inputPTRFocused = false
                    screenModelPTRValue.translatePTR(
                        settingsPTRValue: settingsPTRValue,
                        servicePTRValue: appModelPTRValue.translationPTRValue,
                        recordsPTRValue: recordsPTRValue,
                        appModelPTRValue: appModelPTRValue
                    )
                }
            )
            .accessibilityIdentifier("ptr.translate.button")
            .padding(.horizontal, 16)
        }
        .padding(.top, 10)
        .padding(.bottom, 8)
        .background {
            palettePTRValue.pureBackgroundPTR.ignoresSafeArea(edges: .bottom)
        }
    }

    private func bottomBarIconPTR(iconPTRValue: String, labelPTRValue: String, actionPTRValue: @escaping () -> Void) -> some View {
        Button(action: actionPTRValue) {
            VStack(spacing: 3) {
                Image(systemName: iconPTRValue)
                    .font(.system(size: 18, weight: .medium))
                Text(verbatim: labelPTRValue)
                    .font(.system(size: 9, weight: .medium))
            }
            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }

    private func startPTRSpeaking() {
        inputPTRFocused = false
        Task {
            await speechPTRValue.startPTRRecognition(
                languagePTRCode: settingsPTRValue.sourcePTRLanguageCode == LanguagePTRCatalog.automaticPTRCode
                    ? "en"
                    : settingsPTRValue.sourcePTRLanguageCode,
                preferOnDevicePTRValue: true
            )
        }
    }

    private func speakPTRResult() {
        guard let resultPTRValue = screenModelPTRValue.resultPTRValue else { return }
        speechPTRValue.speakPTR(
            textPTRValue: resultPTRValue.translatedPTRText,
            languagePTRCode: settingsPTRValue.targetPTRLanguageCode,
            speedPTRValue: settingsPTRValue.aiPTRVoiceSpeed
        )
    }

    private func exportPTRCurrentPDF() {
        guard let recordPTRIdentifier = screenModelPTRValue.recordPTRIdentifier,
              let recordPTRValue = recordsPTRValue.recordPTR(forPTRIdentifier: recordPTRIdentifier),
              let urlPTRValue = PDFPTRExporter.makePTRPDF(
                groupsPTRValue: [PDFPTRExporter.groupPTRRecords([recordPTRValue])].flatMap { $0 }
              ) else {
            appModelPTRValue.showPTRBanner("暂时无法导出 PDF", isErrorPTRValue: true)
            return
        }
        appModelPTRValue.presentPTRShare([urlPTRValue])
    }
}

private struct ContextualInfoPTRSheet: View {
    @Environment(\.dismiss) private var dismissPTRValue
    @Environment(\.ptrPalette) private var palettePTRValue
    let infoPTRValue: ContextualPTRInfo

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(verbatim: infoPTRValue.categoryPTRValue.displayPTRName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Spacer()
                Button {
                    dismissPTRValue()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                        .frame(width: 32, height: 32)
                        .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(18)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(infoPTRValue.rowsPTRValue) { rowPTRValue in
                        VStack(alignment: .leading, spacing: 5) {
                            Text(verbatim: rowPTRValue.titlePTRValue)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palettePTRValue.colorPTR(.actionPurplePTR))
                            Text(verbatim: rowPTRValue.valuePTRValue)
                                .font(.system(size: 15))
                                .foregroundStyle(palettePTRValue.primaryTextPTR)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    Text(verbatim: "以上内容由本地词典生成，可能不完整。")
                        .font(.system(size: 10))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
    }
}
