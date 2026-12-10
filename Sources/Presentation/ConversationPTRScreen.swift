// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI
import UIKit

struct ConversationPTRMessage: Identifiable {
    let id = UUID()
    let originalPTRValue: String
    let translatedPTRValue: String
    let languagePTRCode: String
    let targetPTRLanguageCode: String
    let isPTRFromSource: Bool
    let datePTRValue = Date()
}

struct ConversationPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @EnvironmentObject private var speechPTRValue: SpeechPTRManager
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue

    @State private var messagesPTRValue: [ConversationPTRMessage] = []
    @State private var activePTRIsSource = true
    @State private var showModePTRSelection = true
    @State private var isPTRTranslating = false
    @State private var manualPTRText = ""
    @State private var showFeedbackPTRPrompt = false
    @State private var feedbackPTRSubmitted = false
    @State private var handsfreePTRPercent = 100
    @State private var handledPTRTranscript = ""
    @State private var hasPTRConsumedQuota = false
    @State private var conversationEndedPTRCount = 0
    @State private var pulsePTRScale: CGFloat = 1.0

    private var activeLanguagePTRValue: LanguagePTRValue {
        activePTRIsSource ? settingsPTRValue.sourcePTRLanguage : settingsPTRValue.targetPTRLanguage
    }

    private var otherLanguagePTRValue: LanguagePTRValue {
        activePTRIsSource ? settingsPTRValue.targetPTRLanguage : settingsPTRValue.sourcePTRLanguage
    }

    private var isPTRHandsfree: Bool {
        settingsPTRValue.voicePTRConversationMode == "handsfree"
    }

    var body: some View {
        ZStack {
            palettePTRValue.backgroundGradientPTR.ignoresSafeArea()
            VStack(spacing: 0) {
                topBarPTR
                languagePanelsPTR
                messagesAreaPTR
                bottomControlsPTR
            }
            if showModePTRSelection {
                modeSelectionPTR
            }
            if showFeedbackPTRPrompt {
                feedbackOverlayPTR
            }
        }
        .ptrHideSystemNavigation()
        .onChange(of: speechPTRValue.transcriptPTRValue) { newPTRValue in
            guard speechPTRValue.isPTRRecording else { return }
            if !newPTRValue.isEmpty {
                handledPTRTranscript = newPTRValue
            }
        }
        .onChange(of: speechPTRValue.isPTRFinal) { newPTRValue in
            guard newPTRValue, !handledPTRTranscript.isEmpty else { return }
            let textPTRValue = handledPTRTranscript
            handledPTRTranscript = ""
            speechPTRValue.isPTRFinal = false
            handlePTRTranscript(textPTRValue)
        }
        .onChange(of: speechPTRValue.errorPTRValue) { newPTRValue in
            if let newPTRValue {
                appModelPTRValue.showPTRBanner(newPTRValue, isErrorPTRValue: true)
                speechPTRValue.errorPTRValue = nil
            }
        }
        .onChange(of: speechPTRValue.isPTRRecording) { newPTRValue in
            withAnimation(newPTRValue ? .easeInOut(duration: 0.6).repeatForever(autoreverses: true) : .easeOut(duration: 0.2)) {
                pulsePTRScale = newPTRValue ? 1.18 : 1.0
            }
        }
    }

    private var topBarPTR: some View {
        HStack(spacing: 10) {
            Button {
                attemptPTRClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                    .frame(width: 40, height: 40)
                    .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("结束对话")
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: "对话翻译")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Text(verbatim: isPTRHandsfree ? "免手持模式" : "手动模式")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            }
            Spacer()
            Button {
                appModelPTRValue.navigatePTR(to: .historyPTR)
            } label: {
                Image(systemName: "clock.arrow.circlepath")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    .frame(width: 36, height: 36)
                    .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("查看历史记录")
            Button {
                appModelPTRValue.pushPTR(.voiceOptionsPTR)
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    .frame(width: 36, height: 36)
                    .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("语音设置")
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var languagePanelsPTR: some View {
        HStack(spacing: 8) {
            languagePanelPTR(isSourcePTRValue: true)
            Button {
                withAnimation(.snappy) {
                    activePTRIsSource.toggle()
                }
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(palettePTRValue.actionPTR)
                    .frame(width: 34, height: 34)
                    .background(palettePTRValue.actionPTR.opacity(0.12))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("切换当前说话方向")
            languagePanelPTR(isSourcePTRValue: false)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private func languagePanelPTR(isSourcePTRValue: Bool) -> some View {
        let isActivePTRValue = activePTRIsSource == isSourcePTRValue
        let languagePTRValue = isSourcePTRValue ? settingsPTRValue.sourcePTRLanguage : settingsPTRValue.targetPTRLanguage
        return VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text(verbatim: isSourcePTRValue ? "左侧" : "右侧")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                if isActivePTRValue {
                    Circle()
                        .fill(palettePTRValue.successPTR)
                        .frame(width: 5, height: 5)
                }
            }
            Text(verbatim: languagePTRValue.displayPTRName)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(isActivePTRValue ? .white : palettePTRValue.primaryTextPTR)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(
            isActivePTRValue
                ? palettePTRValue.actionPTR
                : palettePTRValue.pureBackgroundPTR
        )
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var messagesAreaPTR: some View {
        ScrollViewReader { proxyPTRValue in
            ScrollView {
                if messagesPTRValue.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "waveform.circle")
                            .font(.system(size: 40, weight: .light))
                            .foregroundStyle(palettePTRValue.actionPTR.opacity(0.7))
                        Text(verbatim: isPTRHandsfree ? "开始说话，免手持模式会自动切换对话方向" : "点击麦克风，开始双向对话翻译")
                            .font(.system(size: 13))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                    }
                    .padding(.top, 60)
                } else {
                    VStack(spacing: 8) {
                        ForEach(messagesPTRValue) { messagePTRValue in
                            conversationBubblePTR(messagePTRValue)
                                .id(messagePTRValue.id)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
            }
            .onChange(of: messagesPTRValue.count) { _ in
                if let lastPTRValue = messagesPTRValue.last {
                    withAnimation { proxyPTRValue.scrollTo(lastPTRValue.id, anchor: .bottom) }
                }
            }
        }
        .frame(maxHeight: .infinity)
    }

    private func conversationBubblePTR(_ messagePTRValue: ConversationPTRMessage) -> some View {
        HStack {
            if messagePTRValue.isPTRFromSource { Spacer(minLength: 34) }
            VStack(alignment: .leading, spacing: 5) {
                Text(verbatim: messagePTRValue.originalPTRValue)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                    .multilineTextAlignment(.leading)
                Divider().background(palettePTRValue.separatorPTR.opacity(0.4))
                HStack(alignment: .top, spacing: 4) {
                    Text(verbatim: messagePTRValue.translatedPTRValue)
                        .font(.system(size: 13))
                        .foregroundStyle(palettePTRValue.actionPTR)
                    Spacer(minLength: 0)
                    Button {
                        speechPTRValue.speakPTR(
                            textPTRValue: messagePTRValue.translatedPTRValue,
                            languagePTRCode: messagePTRValue.targetPTRLanguageCode,
                            speedPTRValue: settingsPTRValue.aiPTRVoiceSpeed
                        )
                    } label: {
                        Image(systemName: "play.circle")
                            .font(.system(size: 15))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    }
                    .buttonStyle(.plain)
                }
                Text(verbatim: "\(LanguagePTRCatalog.displayPTRName(forPTRCode: messagePTRValue.languagePTRCode)) → \(LanguagePTRCatalog.displayPTRName(forPTRCode: messagePTRValue.targetPTRLanguageCode))")
                    .font(.system(size: 9))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
            }
            .padding(12)
            .background(
                messagePTRValue.isPTRFromSource
                    ? palettePTRValue.actionPTR.opacity(0.1)
                    : palettePTRValue.pureBackgroundPTR
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            if !messagePTRValue.isPTRFromSource { Spacer(minLength: 34) }
        }
    }

    private var bottomControlsPTR: some View {
        VStack(spacing: 10) {
            if isPTRHandsfree {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 9))
                    Text(verbatim: handsfreePTRPercent > 20 ? "免手持额度 \(handsfreePTRPercent)%" : "即将切换到手动模式")
                        .font(.system(size: 10, weight: .medium))
                }
                .foregroundStyle(handsfreePTRPercent > 20 ? palettePTRValue.colorPTR(.labelSecondaryPTR) : palettePTRValue.warningPTR)
            }
            HStack(spacing: 22) {
                Button {
                    showModePTRSelection = true
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: isPTRHandsfree ? "hand.wave" : "hand.tap")
                            .font(.system(size: 16, weight: .medium))
                        Text(verbatim: isPTRHandsfree ? "免手持" : "手动")
                            .font(.system(size: 9, weight: .medium))
                    }
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    .frame(width: 56)
                }
                .buttonStyle(.plain)
                Button {
                    if speechPTRValue.isPTRRecording {
                        speechPTRValue.stopPTRRecognition()
                    } else {
                        startPTRRecognition()
                    }
                } label: {
                    ZStack {
                        if speechPTRValue.isPTRRecording {
                            Circle()
                                .fill(palettePTRValue.actionPTR.opacity(0.18))
                                .frame(width: 88, height: 88)
                                .scaleEffect(pulsePTRScale)
                        }
                        Circle()
                            .fill(palettePTRValue.actionPTR)
                            .frame(width: 66, height: 66)
                            .shadow(color: palettePTRValue.actionPTR.opacity(0.35), radius: 12, y: 6)
                        Image(systemName: speechPTRValue.isPTRRecording ? "stop.fill" : "mic.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 92, height: 92)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.conversation.mic")
                .accessibilityLabel(speechPTRValue.isPTRRecording ? "停止录音" : "开始说话")
                Button {
                    withAnimation(.snappy) { activePTRIsSource.toggle() }
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.system(size: 16, weight: .medium))
                        Text(verbatim: "切换")
                            .font(.system(size: 9, weight: .medium))
                    }
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    .frame(width: 56)
                }
                .buttonStyle(.plain)
            }
            Text(verbatim: speechPTRValue.isPTRRecording
                ? "我正在聆听…点按停止并翻译"
                : (isPTRTranslating ? "正在翻译…" : "点按麦克风开始说话"))
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(speechPTRValue.isPTRRecording
                    ? palettePTRValue.actionPTR
                    : palettePTRValue.colorPTR(.labelSecondaryPTR))
            HStack(spacing: 8) {
                TextField(text: $manualPTRText) {
                    Text(verbatim: "手动输入（无障碍备用）")
                }
                .font(.system(size: 12))
                .padding(.horizontal, 10)
                .frame(height: 36)
                .background(palettePTRValue.pureBackgroundPTR)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                Button {
                    let textPTRValue = manualPTRText.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !textPTRValue.isEmpty else { return }
                    manualPTRText = ""
                    handlePTRTranscript(textPTRValue)
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(palettePTRValue.actionPTR)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .disabled(isPTRTranslating)
                .accessibilityIdentifier("ptr.conversation.send")
            }
            .padding(.horizontal, 22)
        }
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(palettePTRValue.pureBackgroundPTR)
    }

    private var modeSelectionPTR: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(verbatim: "选择对话模式")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                    Spacer()
                    Button {
                        withAnimation { showModePTRSelection = false }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            .frame(width: 28, height: 28)
                            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                modeOptionPTR(
                    modePTRValue: "handsfree",
                    iconPTRValue: "hand.wave",
                    titlePTRValue: "免手持模式",
                    detailPTRValue: "无需点按或长按，自动检测说话并切换方向。"
                )
                modeOptionPTR(
                    modePTRValue: "defaultMode",
                    iconPTRValue: "hand.tap",
                    titlePTRValue: "手动模式",
                    detailPTRValue: "通过点按控制每一次说话，适合安静环境。"
                )
                Text(verbatim: "可随时在底部切换模式。免手持模式有每日额度。")
                    .font(.system(size: 10))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
            }
            .padding(18)
            .background(palettePTRValue.backgroundGradientPTR)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .padding(.horizontal, 22)
        }
        .transition(.opacity)
    }

    private func modeOptionPTR(
        modePTRValue: String,
        iconPTRValue: String,
        titlePTRValue: String,
        detailPTRValue: String
    ) -> some View {
        Button {
            settingsPTRValue.voicePTRConversationMode = modePTRValue
            withAnimation { showModePTRSelection = false }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: iconPTRValue)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(palettePTRValue.actionPTR)
                    .frame(width: 44, height: 44)
                    .background(palettePTRValue.actionPTR.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: titlePTRValue)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                    Text(verbatim: detailPTRValue)
                        .font(.system(size: 11))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                if settingsPTRValue.voicePTRConversationMode == modePTRValue {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(palettePTRValue.actionPTR)
                }
            }
            .padding(12)
            .background(palettePTRValue.pureBackgroundPTR)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var feedbackOverlayPTR: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "heart.text.square")
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(palettePTRValue.actionPTR)
                Text(verbatim: "你喜欢这次对话吗？")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Text(verbatim: "请花一点时间评价你的体验。")
                    .font(.system(size: 12))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                HStack(spacing: 12) {
                    Button {
                        submitPTRFeedback()
                    } label: {
                        Label("喜欢", systemImage: "hand.thumbsup.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(palettePTRValue.successPTR)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    Button {
                        submitPTRFeedback()
                    } label: {
                        Label("不太满意", systemImage: "hand.thumbsdown")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                            .frame(maxWidth: .infinity)
                            .frame(height: 42)
                            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(20)
            .background(palettePTRValue.backgroundGradientPTR)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .padding(.horizontal, 30)
        }
    }

    private func startPTRRecognition() {
        let languagePTRValue = activeLanguagePTRValue
        if settingsPTRValue.sourcePTRLanguageCode == settingsPTRValue.targetPTRLanguageCode {
            appModelPTRValue.showPTRBanner("请选择两种不同的语言", isErrorPTRValue: true)
            return
        }
        if !hasPTRConsumedQuota {
            guard appModelPTRValue.consumePTRFeatureQuota(.conversationPTR, paywallReasonPTRValue: .voiceQuotaPTR) else {
                return
            }
            hasPTRConsumedQuota = true
        }
        Task {
            await speechPTRValue.startPTRRecognition(
                languagePTRCode: languagePTRValue.codePTRValue,
                preferOnDevicePTRValue: true
            )
        }
    }

    private func handlePTRTranscript(_ textPTRValue: String) {
        guard !textPTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !isPTRTranslating else { return }
        isPTRTranslating = true
        let sourcePTRLanguage = activeLanguagePTRValue
        let targetPTRLanguage = otherLanguagePTRValue
        Task {
            defer { isPTRTranslating = false }
            do {
                let requestPTRValue = TranslationPTRRequest(
                    textPTRValue: textPTRValue,
                    sourcePTRLanguageCode: sourcePTRLanguage.codePTRValue,
                    targetPTRLanguageCode: targetPTRLanguage.codePTRValue,
                    preferPTROffline: true,
                    modelPTRValue: settingsPTRValue.translationPTRModel,
                    wantsPTRTransliteration: false
                )
                let responsePTRValue = try await appModelPTRValue.translationPTRValue.translatePTRRequest(
                    requestPTRValue,
                    configurationPTRValue: settingsPTRValue.servicePTRConfiguration
                )
                let messagePTRValue = ConversationPTRMessage(
                    originalPTRValue: textPTRValue,
                    translatedPTRValue: responsePTRValue.translatedPTRText,
                    languagePTRCode: sourcePTRLanguage.codePTRValue,
                    targetPTRLanguageCode: targetPTRLanguage.codePTRValue,
                    isPTRFromSource: activePTRIsSource
                )
                messagesPTRValue.append(messagePTRValue)
                conversationEndedPTRCount += 1
                _ = await recordsPTRValue.savePTRTranslation(
                    sourcePTRText: textPTRValue,
                    targetPTRText: responsePTRValue.translatedPTRText,
                    sourcePTRLanguage: sourcePTRLanguage.codePTRValue,
                    targetPTRLanguage: targetPTRLanguage.codePTRValue,
                    sourcePTRKind: "conversation",
                    enginePTRName: "对话翻译"
                )
                speechPTRValue.speakPTR(
                    textPTRValue: responsePTRValue.translatedPTRText,
                    languagePTRCode: targetPTRLanguage.codePTRValue,
                    speedPTRValue: settingsPTRValue.aiPTRVoiceSpeed
                )
                if isPTRHandsfree {
                    handsfreePTRPercent = max(0, handsfreePTRPercent - 20)
                    withAnimation { activePTRIsSource.toggle() }
                    if handsfreePTRPercent <= 20 {
                        settingsPTRValue.voicePTRConversationMode = "defaultMode"
                        appModelPTRValue.showPTRBanner("免手持额度即将用完，已切换到手动模式。", isErrorPTRValue: false)
                    }
                } else {
                    withAnimation { activePTRIsSource.toggle() }
                }
            } catch {
                appModelPTRValue.showPTRBanner(error.localizedDescription, isErrorPTRValue: true)
            }
        }
    }

    private func attemptPTRClose() {
        if !settingsPTRValue.feedbackPTRAppeared && conversationEndedPTRCount > 0 {
            showFeedbackPTRPrompt = true
        } else {
            appModelPTRValue.navigatePTR(to: .homePTR)
        }
    }

    private func submitPTRFeedback() {
        settingsPTRValue.feedbackPTRAppeared = true
        showFeedbackPTRPrompt = false
        appModelPTRValue.showPTRBanner("感谢你的反馈")
        appModelPTRValue.navigatePTR(to: .homePTR)
    }
}
