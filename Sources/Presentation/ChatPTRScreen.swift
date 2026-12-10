// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI
import UIKit

@MainActor
final class ChatPTRScreenModel: ObservableObject {
    @Published var messagesPTRValue: [ChatPTRMessage] = []
    @Published var inputPTRValue = ""
    @Published var isPTRStreaming = false
    @Published var quotaPTRExceeded = false
    @Published var errorPTRHUDMessage: String?
    @Published var isPTRResetAlertShowing = false
    @Published var lastFailedPromptPTRValue: String?

    private var streamPTRTask: Task<Void, Never>?
    private var usedFollowUpsPTRValue: Set<String> = []

    var canPTRSend: Bool {
        !inputPTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !isPTRStreaming
            && !quotaPTRExceeded
    }

    static let suggestionsPTRValue: [String] = [
        "“你好，很高兴认识你”用英语怎么说？",
        "帮我解释“serendipity”的含义",
        "把“请把会议改到下午三点”翻译成英语",
        "推荐五个旅行常用短语",
        "“Thank you”还有哪些更正式的说法？",
        "把这句话改写得更礼貌一些"
    ]

    func sendPTRPrompt(
        _ rawPTRValue: String,
        settingsPTRValue: AppPTRSettings,
        aiServicePTRValue: AIPTRService,
        networkPTRValue: NetworkPTRMonitor,
        subscriptionPTRValue: SubscriptionPTRManager,
        appModelPTRValue: AppPTRModel
    ) {
        let trimmedPTRValue = rawPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPTRValue.isEmpty, !isPTRStreaming else { return }
        if !subscriptionPTRValue.isPTRPro,
           settingsPTRValue.remainingPTRQuota(.chatPTR, isProPTRValue: false) <= 0 {
            quotaPTRExceeded = true
            return
        }
        if !subscriptionPTRValue.isPTRPro {
            _ = settingsPTRValue.consumePTRQuota(.chatPTR, isProPTRValue: false)
        }
        inputPTRValue = ""
        lastFailedPromptPTRValue = nil
        messagesPTRValue.append(ChatPTRMessage(rolePTRValue: .userPTR, textPTRValue: trimmedPTRValue))
        let assistantIDPTRValue = UUID()
        messagesPTRValue.append(
            ChatPTRMessage(id: assistantIDPTRValue, rolePTRValue: .assistantPTR, textPTRValue: "", isPTRStreaming: true)
        )
        isPTRStreaming = true
        streamPTRTask?.cancel()
        streamPTRTask = Task { [weak self] in
            guard let self else { return }
            do {
                var accumulatedPTRValue = ""
                let streamPTRValue = aiServicePTRValue.streamPTRChat(
                    messagesPTRValue: self.messagesPTRValue,
                    configurationPTRValue: settingsPTRValue.servicePTRConfiguration,
                    sourcePTRLanguageCode: settingsPTRValue.sourcePTRLanguageCode,
                    targetPTRLanguageCode: settingsPTRValue.targetPTRLanguageCode
                )
                for try await chunkPTRValue in streamPTRValue {
                    if Task.isCancelled { return }
                    accumulatedPTRValue += chunkPTRValue
                    self.updatePTRAssistant(
                        idPTRValue: assistantIDPTRValue,
                        textPTRValue: accumulatedPTRValue,
                        isStreamingPTRValue: true,
                        followUpsPTRValue: [],
                        isErrorPTRValue: false
                    )
                }
                if accumulatedPTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    throw AppPTRError.aiPTRUnavailable
                }
                self.updatePTRAssistant(
                    idPTRValue: assistantIDPTRValue,
                    textPTRValue: accumulatedPTRValue,
                    isStreamingPTRValue: false,
                    followUpsPTRValue: self.makePTRFollowUps(),
                    isErrorPTRValue: false
                )
                self.isPTRStreaming = false
            } catch {
                self.isPTRStreaming = false
                let isOfflinePTRValue = !networkPTRValue.isPTROnline
                let messagePTRValue = isOfflinePTRValue
                    ? "我无法访问网络，请检查网络连接后重试。"
                    : "出了一些问题，需要我再试一次吗？"
                self.updatePTRAssistant(
                    idPTRValue: assistantIDPTRValue,
                    textPTRValue: messagePTRValue,
                    isStreamingPTRValue: false,
                    followUpsPTRValue: [],
                    isErrorPTRValue: true
                )
                self.lastFailedPromptPTRValue = trimmedPTRValue
                self.errorPTRHUDMessage = isOfflinePTRValue ? "无网络连接" : "发生错误"
                appModelPTRValue.showPTRBanner(messagePTRValue, isErrorPTRValue: true)
            }
        }
    }

    func retryPTRLast(
        settingsPTRValue: AppPTRSettings,
        aiServicePTRValue: AIPTRService,
        networkPTRValue: NetworkPTRMonitor,
        subscriptionPTRValue: SubscriptionPTRManager,
        appModelPTRValue: AppPTRModel
    ) {
        guard let lastFailedPromptPTRValue else { return }
        messagesPTRValue.removeAll { $0.isPTRError }
        sendPTRPrompt(
            lastFailedPromptPTRValue,
            settingsPTRValue: settingsPTRValue,
            aiServicePTRValue: aiServicePTRValue,
            networkPTRValue: networkPTRValue,
            subscriptionPTRValue: subscriptionPTRValue,
            appModelPTRValue: appModelPTRValue
        )
    }

    func resetPTR() {
        streamPTRTask?.cancel()
        isPTRStreaming = false
        messagesPTRValue = []
        inputPTRValue = ""
        quotaPTRExceeded = false
        lastFailedPromptPTRValue = nil
        errorPTRHUDMessage = nil
        usedFollowUpsPTRValue = []
    }

    func togglePTRFeedback(idPTRValue: UUID, valuePTRValue: Int) {
        guard let indexPTRValue = messagesPTRValue.firstIndex(where: { $0.id == idPTRValue }) else { return }
        messagesPTRValue[indexPTRValue].feedbackPTRValue = messagesPTRValue[indexPTRValue].feedbackPTRValue == valuePTRValue
            ? nil
            : valuePTRValue
    }

    func togglePTRCollapse(idPTRValue: UUID) {
        guard let indexPTRValue = messagesPTRValue.firstIndex(where: { $0.id == idPTRValue }) else { return }
        messagesPTRValue[indexPTRValue].isPTRCollapsed.toggle()
    }

    func dismissPTRHUD() {
        errorPTRHUDMessage = nil
    }

    private func updatePTRAssistant(
        idPTRValue: UUID,
        textPTRValue: String,
        isStreamingPTRValue: Bool,
        followUpsPTRValue: [String],
        isErrorPTRValue: Bool
    ) {
        guard let indexPTRValue = messagesPTRValue.firstIndex(where: { $0.id == idPTRValue }) else { return }
        messagesPTRValue[indexPTRValue].textPTRValue = textPTRValue
        messagesPTRValue[indexPTRValue].isPTRStreaming = isStreamingPTRValue
        messagesPTRValue[indexPTRValue].followUpsPTRValue = followUpsPTRValue
        messagesPTRValue[indexPTRValue].isPTRError = isErrorPTRValue
    }

    private func makePTRFollowUps() -> [String] {
        let availablePTRValue = ChatPTRFollowUps.poolPTRValue.filter { !usedFollowUpsPTRValue.contains($0) }
        let chosenPTRValue = Array(availablePTRValue.shuffled().prefix(3))
        chosenPTRValue.forEach { usedFollowUpsPTRValue.insert($0) }
        return chosenPTRValue
    }
}

struct ChatPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var networkPTRValue: NetworkPTRMonitor
    @EnvironmentObject private var subscriptionPTRValue: SubscriptionPTRManager
    @EnvironmentObject private var speechPTRValue: SpeechPTRManager
    @Environment(\.ptrPalette) private var palettePTRValue
    @StateObject private var screenModelPTRValue = ChatPTRScreenModel()
    @FocusState private var inputPTRFocused: Bool

    private let avatarEmojisPTRValue = ["🐱", "🐼", "🦊", "🐧", "🐨", "🦄", "🐶", "🐸", "🐵", "🐰"]

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "AI 助手", subtitlePTRValue: "本地智能 · 可配置云端模型", showsPTRMenu: true) {
                Button {
                    screenModelPTRValue.isPTRResetAlertShowing = true
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        .frame(width: 36, height: 36)
                        .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.chat.reset")
                .accessibilityLabel("重置对话")
            }
            if !networkPTRValue.isPTROnline {
                HStack(spacing: 6) {
                    Image(systemName: "wifi.exclamationmark")
                    Text(verbatim: "无网络连接，正在使用本地能力回答")
                        .font(.system(size: 11, weight: .medium))
                }
                .foregroundStyle(palettePTRValue.warningPTR)
                .padding(.vertical, 6)
            }
            messagesViewPTR
            if screenModelPTRValue.quotaPTRExceeded {
                quotaCardPTR
            } else {
                suggestionsStripPTR
            }
            inputBarPTR
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
        .onChange(of: subscriptionPTRValue.isPTRPro) { newPTRValue in
            if newPTRValue {
                screenModelPTRValue.quotaPTRExceeded = false
            }
        }
        .overlay(alignment: .top) {
            if let hudPTRValue = screenModelPTRValue.errorPTRHUDMessage {
                errorHUDPTR(titlePTRValue: hudPTRValue)
                    .padding(.horizontal, 16)
                    .padding(.top, 6)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .alert("重置对话？", isPresented: $screenModelPTRValue.isPTRResetAlertShowing) {
            Button("重置", role: .destructive) {
                screenModelPTRValue.resetPTR()
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text(verbatim: "对话记录与输入区将被清空，此操作无法撤销。")
        }
    }

    private var messagesViewPTR: some View {
        ScrollViewReader { proxyPTRValue in
            ScrollView {
                if screenModelPTRValue.messagesPTRValue.isEmpty {
                    VStack(spacing: 18) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 46, weight: .medium))
                            .foregroundStyle(palettePTRValue.colorPTR(.actionPurplePTR))
                            .frame(width: 92, height: 92)
                            .background(palettePTRValue.colorPTR(.actionPurplePTR).opacity(0.1))
                            .clipShape(Circle())
                        Text(verbatim: "有什么可以帮你的？")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                        Text(verbatim: "可以让我翻译、解释词语，或者帮你改写一段话。")
                            .font(.system(size: 13))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 28)
                        VStack(spacing: 8) {
                            ForEach(ChatPTRScreenModel.suggestionsPTRValue.prefix(4), id: \.self) { suggestionPTRValue in
                                Button {
                                    screenModelPTRValue.sendPTRPrompt(
                                        suggestionPTRValue,
                                        settingsPTRValue: settingsPTRValue,
                                        aiServicePTRValue: appModelPTRValue.aiPTRValue,
                                        networkPTRValue: networkPTRValue,
                                        subscriptionPTRValue: subscriptionPTRValue,
                                        appModelPTRValue: appModelPTRValue
                                    )
                                    inputPTRFocused = false
                                } label: {
                                    HStack {
                                        Text(verbatim: suggestionPTRValue)
                                            .font(.system(size: 13))
                                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                                            .multilineTextAlignment(.leading)
                                        Spacer()
                                        Image(systemName: "arrow.up.right")
                                            .font(.system(size: 10, weight: .semibold))
                                            .foregroundStyle(palettePTRValue.actionPTR)
                                    }
                                    .padding(12)
                                    .background(palettePTRValue.pureBackgroundPTR)
                                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.top, 24)
                    .padding(.bottom, 16)
                } else {
                    VStack(spacing: 12) {
                        ForEach(screenModelPTRValue.messagesPTRValue) { messagePTRValue in
                            chatBubblePTR(messagePTRValue)
                                .id(messagePTRValue.id)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: screenModelPTRValue.messagesPTRValue.last?.textPTRValue) { _ in
                if let lastPTRValue = screenModelPTRValue.messagesPTRValue.last {
                    proxyPTRValue.scrollTo(lastPTRValue.id, anchor: .bottom)
                }
            }
        }
    }

    private func chatBubblePTR(_ messagePTRValue: ChatPTRMessage) -> some View {
        HStack(alignment: .top, spacing: 8) {
            if messagePTRValue.rolePTRValue == .userPTR { Spacer(minLength: 50) }
            if messagePTRValue.rolePTRValue == .assistantPTR {
                Text(verbatim: avatarPTR(forPTRMessage: messagePTRValue))
                    .font(.system(size: 18))
                    .frame(width: 34, height: 34)
                    .background(palettePTRValue.pureBackgroundPTR)
                    .clipShape(Circle())
            }
            VStack(alignment: .leading, spacing: 6) {
                if messagePTRValue.isPTRStreaming && messagePTRValue.textPTRValue.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(0..<3, id: \.self) { indexPTRValue in
                            Circle()
                                .fill(palettePTRValue.colorPTR(.labelTertiaryPTR))
                                .frame(width: 6, height: 6)
                                .opacity(0.4 + Double(indexPTRValue) * 0.2)
                        }
                    }
                    .padding(14)
                    .background(
                        messagePTRValue.rolePTRValue == .userPTR
                            ? palettePTRValue.actionPTR
                            : palettePTRValue.pureBackgroundPTR
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        ChatPTRMarkdownView(textPTRValue: messagePTRValue.textPTRValue, isPTRUser: messagePTRValue.rolePTRValue == .userPTR)
                            .lineLimit(messagePTRValue.isPTRCollapsed ? 5 : nil)
                        if messagePTRValue.rolePTRValue == .assistantPTR && !messagePTRValue.isPTRError {
                            Text(verbatim: "AI 生成内容可能不准确，请核对结果。")
                                .font(.system(size: 9))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        }
                    }
                    .padding(12)
                    .background(
                        messagePTRValue.rolePTRValue == .userPTR
                            ? palettePTRValue.actionPTR
                            : palettePTRValue.pureBackgroundPTR
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    if messagePTRValue.rolePTRValue == .assistantPTR && !messagePTRValue.isPTRStreaming {
                        actionRowPTR(messagePTRValue)
                    }
                    if !messagePTRValue.followUpsPTRValue.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(messagePTRValue.followUpsPTRValue, id: \.self) { followUpPTRValue in
                                    Button {
                                        screenModelPTRValue.sendPTRPrompt(
                                            followUpPTRValue,
                                            settingsPTRValue: settingsPTRValue,
                                            aiServicePTRValue: appModelPTRValue.aiPTRValue,
                                            networkPTRValue: networkPTRValue,
                                            subscriptionPTRValue: subscriptionPTRValue,
                                            appModelPTRValue: appModelPTRValue
                                        )
                                    } label: {
                                        Text(verbatim: followUpPTRValue)
                                            .font(.system(size: 11, weight: .medium))
                                            .foregroundStyle(palettePTRValue.actionPTR)
                                            .padding(.horizontal, 10)
                                            .frame(height: 28)
                                            .background(palettePTRValue.actionPTR.opacity(0.08))
                                            .clipShape(Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: UIScreen.main.bounds.width * 0.78, alignment: .leading)
            if messagePTRValue.rolePTRValue == .userPTR { Spacer(minLength: 0) }
        }
    }

    private func actionRowPTR(_ messagePTRValue: ChatPTRMessage) -> some View {
        HStack(spacing: 14) {
            if messagePTRValue.isPTRError, screenModelPTRValue.lastFailedPromptPTRValue != nil {
                Button {
                    screenModelPTRValue.retryPTRLast(
                        settingsPTRValue: settingsPTRValue,
                        aiServicePTRValue: appModelPTRValue.aiPTRValue,
                        networkPTRValue: networkPTRValue,
                        subscriptionPTRValue: subscriptionPTRValue,
                        appModelPTRValue: appModelPTRValue
                    )
                } label: {
                    Label("重试", systemImage: "arrow.counterclockwise")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                }
                .buttonStyle(.plain)
            } else {
                chatActionPTR(iconPTRValue: "doc.on.doc") {
                    UIPasteboard.general.string = messagePTRValue.textPTRValue
                    appModelPTRValue.showPTRBanner("消息已复制")
                }
                chatActionPTR(iconPTRValue: "square.and.arrow.up") {
                    appModelPTRValue.presentPTRShare([messagePTRValue.textPTRValue])
                }
                chatActionPTR(iconPTRValue: "speaker.wave.2") {
                    speechPTRValue.speakPTR(
                        textPTRValue: messagePTRValue.textPTRValue,
                        languagePTRCode: settingsPTRValue.targetPTRLanguageCode,
                        speedPTRValue: settingsPTRValue.aiPTRVoiceSpeed
                    )
                }
                chatActionPTR(
                    iconPTRValue: messagePTRValue.feedbackPTRValue == 1 ? "hand.thumbsup.fill" : "hand.thumbsup"
                ) {
                    screenModelPTRValue.togglePTRFeedback(idPTRValue: messagePTRValue.id, valuePTRValue: 1)
                }
                chatActionPTR(
                    iconPTRValue: messagePTRValue.feedbackPTRValue == -1 ? "hand.thumbsdown.fill" : "hand.thumbsdown"
                ) {
                    screenModelPTRValue.togglePTRFeedback(idPTRValue: messagePTRValue.id, valuePTRValue: -1)
                }
                if messagePTRValue.textPTRValue.count > 240 {
                    chatActionPTR(iconPTRValue: messagePTRValue.isPTRCollapsed ? "chevron.down.circle" : "chevron.up.circle") {
                        screenModelPTRValue.togglePTRCollapse(idPTRValue: messagePTRValue.id)
                    }
                }
            }
        }
        .padding(.leading, 4)
    }

    private func chatActionPTR(iconPTRValue: String, actionPTRValue: @escaping () -> Void) -> some View {
        Button(action: actionPTRValue) {
            Image(systemName: iconPTRValue)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
        }
        .buttonStyle(.plain)
    }

    private var suggestionsStripPTR: some View {
        Group {
            if screenModelPTRValue.messagesPTRValue.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ChatPTRScreenModel.suggestionsPTRValue, id: \.self) { suggestionPTRValue in
                            HStack(spacing: 4) {
                                Button {
                                    screenModelPTRValue.sendPTRPrompt(
                                        suggestionPTRValue,
                                        settingsPTRValue: settingsPTRValue,
                                        aiServicePTRValue: appModelPTRValue.aiPTRValue,
                                        networkPTRValue: networkPTRValue,
                                        subscriptionPTRValue: subscriptionPTRValue,
                                        appModelPTRValue: appModelPTRValue
                                    )
                                    inputPTRFocused = false
                                } label: {
                                    Text(verbatim: suggestionPTRValue)
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                                        .lineLimit(1)
                                }
                                .buttonStyle(.plain)
                                Button {
                                    screenModelPTRValue.inputPTRValue = suggestionPTRValue
                                    inputPTRFocused = true
                                } label: {
                                    Image(systemName: "plus.circle")
                                        .font(.system(size: 11))
                                        .foregroundStyle(palettePTRValue.actionPTR)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("将建议词填入输入框")
                            }
                            .padding(.horizontal, 10)
                            .frame(height: 30)
                            .background(palettePTRValue.pureBackgroundPTR)
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .frame(height: 42)
            }
        }
    }

    private var quotaCardPTR: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: "sparkles")
                    .foregroundStyle(palettePTRValue.colorPTR(.actionOrangePTR))
                Text(verbatim: "今日免费对话次数已用完")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Spacer()
            }
            Text(verbatim: "订阅会员后可继续与 AI 助手不限次数对话。")
                .font(.system(size: 11))
                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                appModelPTRValue.presentPTRPaywall(.chatQuotaPTR)
            } label: {
                Text(verbatim: "查看订阅方案")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background(palettePTRValue.actionPTR)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(14)
        .background(palettePTRValue.pureBackgroundPTR)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var inputBarPTR: some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField(text: $screenModelPTRValue.inputPTRValue, axis: .vertical) {
                Text(verbatim: "输入你的问题…")
            }
            .lineLimit(1...4)
            .font(.system(size: 15))
            .foregroundStyle(palettePTRValue.primaryTextPTR)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .focused($inputPTRFocused)
            .disabled(screenModelPTRValue.isPTRStreaming)
            .accessibilityIdentifier("ptr.chat.input")
            Button {
                let promptPTRValue = screenModelPTRValue.inputPTRValue
                screenModelPTRValue.sendPTRPrompt(
                    promptPTRValue,
                    settingsPTRValue: settingsPTRValue,
                    aiServicePTRValue: appModelPTRValue.aiPTRValue,
                    networkPTRValue: networkPTRValue,
                    subscriptionPTRValue: subscriptionPTRValue,
                    appModelPTRValue: appModelPTRValue
                )
                inputPTRFocused = false
            } label: {
                Image(systemName: screenModelPTRValue.isPTRStreaming ? "hourglass" : "arrow.up.circle.fill")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(screenModelPTRValue.canPTRSend ? palettePTRValue.actionPTR : palettePTRValue.colorPTR(.labelTertiaryPTR))
            }
            .buttonStyle(.plain)
            .disabled(!screenModelPTRValue.canPTRSend)
            .accessibilityIdentifier("ptr.chat.send")
            .accessibilityLabel("发送消息")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(palettePTRValue.pureBackgroundPTR)
    }

    private func errorHUDPTR(titlePTRValue: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: titlePTRValue.contains("网络") ? "wifi.exclamationmark" : "arrow.counterclockwise")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                Text(verbatim: titlePTRValue.contains("网络") ? "请检查 Internet 连接后重试。" : "请重试。")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
            Button {
                screenModelPTRValue.dismissPTRHUD()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(palettePTRValue.colorPTR(.actionRedPTR).opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func avatarPTR(forPTRMessage messagePTRValue: ChatPTRMessage) -> String {
        let indexPTRValue = abs(messagePTRValue.id.hashValue) % avatarEmojisPTRValue.count
        return avatarEmojisPTRValue[indexPTRValue]
    }
}

private struct ChatPTRMarkdownView: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    let textPTRValue: String
    let isPTRUser: Bool

    var body: some View {
        if let attributedPTRValue = try? AttributedString(
            markdown: textPTRValue,
            options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        ) {
            Text(attributedPTRValue)
                .font(.system(size: 14))
                .foregroundStyle(isPTRUser ? Color.white : palettePTRValue.primaryTextPTR)
                .textSelection(.enabled)
        } else {
            Text(verbatim: textPTRValue)
                .font(.system(size: 14))
                .foregroundStyle(isPTRUser ? Color.white : palettePTRValue.primaryTextPTR)
                .textSelection(.enabled)
        }
    }
}
