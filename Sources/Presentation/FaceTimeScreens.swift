// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI

struct FaceTimeConfigPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.ptrPalette) private var palettePTRValue

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "通话翻译", showsPTRBack: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    PTRCard {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 10) {
                                Image(systemName: "person.wave.2")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.actionPTR)
                                    .frame(width: 44, height: 44)
                                    .background(palettePTRValue.actionPTR.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(verbatim: "FaceTime 与 SharePlay")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                                    Text(verbatim: "在通话中实时翻译双方的语音")
                                        .font(.system(size: 11))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                }
                            }
                            Text(verbatim: "系统通话翻译需要 SharePlay 群组会话权限（com.apple.developer.group-session）。当前构建未配置该权限，因此只能提供应用内的通话翻译演示与界面预览。")
                                .font(.system(size: 12))
                                .foregroundStyle(palettePTRValue.warningPTR)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    PTRSettingsGroup(titlePTRValue: "当前语言") {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(verbatim: settingsPTRValue.sourcePTRLanguage.displayPTRName)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                                Text(verbatim: "对话双方的语言")
                                    .font(.system(size: 11))
                                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            }
                            Spacer()
                            Image(systemName: "arrow.left.arrow.right")
                                .foregroundStyle(palettePTRValue.actionPTR)
                            Spacer()
                            VStack(alignment: .trailing, spacing: 3) {
                                Text(verbatim: settingsPTRValue.targetPTRLanguage.displayPTRName)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                                Text(verbatim: "译文语言")
                                    .font(.system(size: 11))
                                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            }
                        }
                        .padding(14)
                    }
                    PTRSettingsGroup(titlePTRValue: "降级提示") {
                        degradationRowPTR(iconPTRValue: "exclamationmark.triangle", titlePTRValue: "SharePlay 不可用", detailPTRValue: "提示当前无法建立或加入群组会话。")
                        PTRSettingsDivider()
                        degradationRowPTR(iconPTRValue: "wifi.exclamationmark", titlePTRValue: "网络断开", detailPTRValue: "提示 No connection，并提供重试入口。")
                        PTRSettingsDivider()
                        degradationRowPTR(iconPTRValue: "person.badge.minus", titlePTRValue: "离开通话", detailPTRValue: "提醒离开会丢失当前翻译会话。")
                    }
                    Button {
                        appModelPTRValue.pushPTR(.faceTimeSessionPTR)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "play.circle.fill")
                            Text(verbatim: "打开通话翻译演示")
                                .font(.system(size: 15, weight: .semibold))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .padding(14)
                        .background(palettePTRValue.pureBackgroundPTR)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    Text(verbatim: "启用系统通话翻译需要：配置 App Group 与 SharePlay 群组会话权限、在 App Store Connect 创建对应配置，并通过真机验证。")
                        .font(.system(size: 11))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        .padding(.horizontal, 4)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }

    private func degradationRowPTR(iconPTRValue: String, titlePTRValue: String, detailPTRValue: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: iconPTRValue)
                .foregroundStyle(palettePTRValue.colorPTR(.actionOrangePTR))
                .frame(width: 28, height: 28)
                .background(palettePTRValue.colorPTR(.actionOrangePTR).opacity(0.1))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Text(verbatim: detailPTRValue)
                    .font(.system(size: 11))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            }
            Spacer()
        }
        .padding(14)
    }
}

struct FaceTimeSessionPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var networkPTRValue: NetworkPTRMonitor
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue
    @State private var confirmingPTREnd = false
    @State private var showingPTRWaiting = true
    @State private var inputPTRValue = ""
    @State private var messagesPTRValue: [FaceTimeDemoPTRMessage] = FaceTimeDemoPTRMessage.initial
    @State private var isPTRTranslating = false
    @State private var showPTRNetworkAlert = false

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "通话翻译", subtitlePTRValue: "演示模式", showsPTRBack: true) {
                Button {
                    appModelPTRValue.presentPTRShare(["来自随身翻译器通话翻译的译文"])
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .frame(width: 36, height: 36)
                        .background(palettePTRValue.actionPTR.opacity(0.12))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            ScrollViewReader { proxyPTRValue in
                ScrollView {
                    VStack(spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "person.3.fill")
                                .font(.system(size: 10))
                            Text(verbatim: showingPTRWaiting ? "等待其他人加入…" : "群组会话演示")
                                .font(.system(size: 11, weight: .medium))
                        }
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        .padding(.horizontal, 12)
                        .frame(height: 28)
                        .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                        .clipShape(Capsule())
                        ForEach(messagesPTRValue) { messagePTRValue in
                            faceTimeMessagePTR(messagePTRValue)
                                .id(messagePTRValue.id)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                .onChange(of: messagesPTRValue.count) { _ in
                    if let lastPTRValue = messagesPTRValue.last {
                        withAnimation { proxyPTRValue.scrollTo(lastPTRValue.id, anchor: .bottom) }
                    }
                }
            }
            VStack(spacing: 10) {
                HStack(spacing: 9) {
                    Text(verbatim: "\(settingsPTRValue.sourcePTRLanguage.displayPTRName) ⇄ \(settingsPTRValue.targetPTRLanguage.displayPTRName)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    Spacer()
                    Button {
                        appModelPTRValue.pushPTR(.languagePTR(isSource: true))
                    } label: {
                        Text(verbatim: "切换语言")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(palettePTRValue.actionPTR)
                    }
                    .buttonStyle(.plain)
                }
                HStack(spacing: 10) {
                    TextField(text: $inputPTRValue) {
                        Text(verbatim: "输入一句演示台词…")
                    }
                    .font(.system(size: 13))
                    .padding(.horizontal, 12)
                    .frame(height: 42)
                    .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Button {
                        sendPTRDemo()
                    } label: {
                        Image(systemName: "paperplane.fill")
                            .foregroundStyle(.white)
                            .frame(width: 42, height: 42)
                            .background(palettePTRValue.actionPTR)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .disabled(inputPTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isPTRTranslating)
                }
                Button {
                    confirmingPTREnd = true
                } label: {
                    Text(verbatim: "结束通话翻译")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(palettePTRValue.errorPTR)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                }
                .buttonStyle(.plain)
            }
            .padding(14)
            .background(palettePTRValue.pureBackgroundPTR)
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
        .task {
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            withAnimation { showingPTRWaiting = false }
        }
        .confirmationDialog("结束通话翻译", isPresented: $confirmingPTREnd, titleVisibility: .visible) {
            Button("为所有人结束", role: .destructive) { dismissPTRValue() }
            Button("仅为自己结束", role: .destructive) { dismissPTRValue() }
            Button("取消", role: .cancel) {}
        } message: {
            Text(verbatim: "离开会丢失当前的通话翻译会话。")
        }
        .onAppear {
            if !networkPTRValue.isPTROnline { showPTRNetworkAlert = true }
        }
        .onChange(of: networkPTRValue.isPTROnline) { newPTRValue in
            if !newPTRValue { showPTRNetworkAlert = true }
        }
        .alert("网络连接", isPresented: $showPTRNetworkAlert) {
            Button("重试", role: .cancel) {}
        } message: {
            Text(verbatim: "网络已断开，通话翻译可能无法继续。")
        }
    }

    private func faceTimeMessagePTR(_ messagePTRValue: FaceTimeDemoPTRMessage) -> some View {
        HStack(alignment: .top) {
            if messagePTRValue.isUserPTRValue { Spacer(minLength: 40) }
            VStack(alignment: .leading, spacing: 5) {
                Text(verbatim: messagePTRValue.titlePTRValue)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                Text(verbatim: messagePTRValue.textPTRValue)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Text(verbatim: messagePTRValue.translationPTRValue)
                    .font(.system(size: 13))
                    .foregroundStyle(palettePTRValue.actionPTR)
            }
            .padding(12)
            .background(palettePTRValue.pureBackgroundPTR)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            if !messagePTRValue.isUserPTRValue { Spacer(minLength: 40) }
        }
    }

    private func sendPTRDemo() {
        let textPTRValue = inputPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !textPTRValue.isEmpty else { return }
        isPTRTranslating = true
        inputPTRValue = ""
        Task {
            defer { isPTRTranslating = false }
            let requestPTRValue = TranslationPTRRequest(
                textPTRValue: textPTRValue,
                sourcePTRLanguageCode: settingsPTRValue.sourcePTRLanguageCode == LanguagePTRCatalog.automaticPTRCode
                    ? "zh-Hans"
                    : settingsPTRValue.sourcePTRLanguageCode,
                targetPTRLanguageCode: settingsPTRValue.targetPTRLanguageCode,
                preferPTROffline: true,
                modelPTRValue: settingsPTRValue.translationPTRModel,
                wantsPTRTransliteration: false
            )
            let responsePTRValue = try? await appModelPTRValue.translationPTRValue.translatePTRRequest(
                requestPTRValue,
                configurationPTRValue: settingsPTRValue.servicePTRConfiguration
            )
            messagesPTRValue.append(
                FaceTimeDemoPTRMessage(
                    titlePTRValue: "我 · \(settingsPTRValue.sourcePTRLanguage.displayPTRName)",
                    textPTRValue: textPTRValue,
                    translationPTRValue: responsePTRValue?.translatedPTRText ?? "（未获得译文）",
                    isUserPTRValue: true
                )
            )
            showingPTRWaiting = false
        }
    }
}

struct FaceTimeDemoPTRMessage: Identifiable {
    let id = UUID()
    let titlePTRValue: String
    let textPTRValue: String
    let translationPTRValue: String
    let isUserPTRValue: Bool

    static let initial: [FaceTimeDemoPTRMessage] = [
        FaceTimeDemoPTRMessage(
            titlePTRValue: "系统",
            textPTRValue: "对方加入了会话",
            translationPTRValue: "通话翻译已准备就绪",
            isUserPTRValue: false
        ),
        FaceTimeDemoPTRMessage(
            titlePTRValue: "对方 · 英语",
            textPTRValue: "Hello! It's great to see you.",
            translationPTRValue: "你好！很高兴见到你。",
            isUserPTRValue: false
        ),
        FaceTimeDemoPTRMessage(
            titlePTRValue: "我 · 简体中文",
            textPTRValue: "你好，最近怎么样？",
            translationPTRValue: "Hello, how have you been recently?",
            isUserPTRValue: true
        )
    ]
}
