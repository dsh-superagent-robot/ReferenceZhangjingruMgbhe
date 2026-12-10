// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI
import UIKit

struct ServiceConfigPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue

    @State private var googleKeyPTRValue = ""
    @State private var microsoftKeyPTRValue = ""
    @State private var microsoftRegionPTRValue = "global"
    @State private var aiEndpointPTRValue = ""
    @State private var aiKeyPTRValue = ""
    @State private var aiModelPTRValue = ""
    @State private var newsEndpointPTRValue = ""
    @State private var newsKeyPTRValue = ""
    @State private var preferCloudPTRValue = false
    @State private var ocrProviderPTRValue = "vision"
    @State private var hasPTRLoaded = false

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "服务与密钥", showsPTRBack: true) {
                Button {
                    savePTR()
                } label: {
                    Text(verbatim: "保存")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .padding(.horizontal, 12)
                        .frame(height: 32)
                        .background(palettePTRValue.actionPTR.opacity(0.12))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.service.save")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(verbatim: "随身翻译器默认使用内置离线词典。配置下方的服务后，可使用更完整的云端翻译、AI、OCR 与新闻能力。")
                            .font(.system(size: 12))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        Text(verbatim: "密钥只保存在本机钥匙串中，不会上传或分享。")
                            .font(.system(size: 11))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                    }
                    .padding(.horizontal, 4)

                    PTRSettingsGroup(titlePTRValue: "云端翻译") {
                        serviceFieldPTR(titlePTRValue: "Google Cloud Translation 密钥", textPTRValue: $googleKeyPTRValue, isSecurePTRValue: true, placeholderPTRValue: "AIza...")
                        PTRSettingsDivider()
                        serviceFieldPTR(titlePTRValue: "Microsoft Translator 密钥", textPTRValue: $microsoftKeyPTRValue, isSecurePTRValue: true, placeholderPTRValue: "订阅密钥")
                        PTRSettingsDivider()
                        serviceFieldPTR(titlePTRValue: "Microsoft 区域", textPTRValue: $microsoftRegionPTRValue, isSecurePTRValue: false, placeholderPTRValue: "global / eastasia")
                        PTRSettingsDivider()
                        toggleRowPTR(
                            titlePTRValue: "优先使用云端翻译",
                            subtitlePTRValue: "关闭时优先使用离线词典",
                            isOnPTRValue: $preferCloudPTRValue
                        )
                    }

                    PTRSettingsGroup(titlePTRValue: "AI 服务（OpenAI 兼容）") {
                        serviceFieldPTR(titlePTRValue: "服务端点", textPTRValue: $aiEndpointPTRValue, isSecurePTRValue: false, placeholderPTRValue: "https://api.openai.com/v1")
                        PTRSettingsDivider()
                        serviceFieldPTR(titlePTRValue: "API 密钥", textPTRValue: $aiKeyPTRValue, isSecurePTRValue: true, placeholderPTRValue: "sk-...")
                        PTRSettingsDivider()
                        serviceFieldPTR(titlePTRValue: "模型名称", textPTRValue: $aiModelPTRValue, isSecurePTRValue: false, placeholderPTRValue: "gpt-4o-mini")
                        PTRSettingsDivider()
                        Text(verbatim: "配置后，AI 助手、写作工具与译文变体会优先使用云端模型。")
                            .font(.system(size: 11))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            .padding(14)
                    }

                    PTRSettingsGroup(titlePTRValue: "文字识别") {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(verbatim: "识别方式")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(palettePTRValue.primaryTextPTR)
                            Picker("识别方式", selection: $ocrProviderPTRValue) {
                                Text(verbatim: "设备端识别（推荐）").tag("vision")
                                Text(verbatim: "Microsoft OCR").tag("microsoft")
                                Text(verbatim: "Google Vision").tag("google")
                            }
                            .pickerStyle(.segmented)
                            Text(verbatim: "云端识别需要上方对应的 Google 或 Microsoft 密钥；失败时会自动回退到设备端识别。")
                                .font(.system(size: 10))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        }
                        .padding(14)
                    }

                    PTRSettingsGroup(titlePTRValue: "新闻服务") {
                        serviceFieldPTR(titlePTRValue: "新闻接口端点", textPTRValue: $newsEndpointPTRValue, isSecurePTRValue: false, placeholderPTRValue: "https://gateway.example.com/")
                        PTRSettingsDivider()
                        serviceFieldPTR(titlePTRValue: "新闻 API 密钥", textPTRValue: $newsKeyPTRValue, isSecurePTRValue: true, placeholderPTRValue: "API Key")
                        PTRSettingsDivider()
                        Text(verbatim: "未配置时，新闻页展示内置示例内容。")
                            .font(.system(size: 11))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            .padding(14)
                    }

                    PTRPrimaryButton(titlePTRValue: "保存配置", actionPTRValue: savePTR)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
        .onAppear {
            guard !hasPTRLoaded else { return }
            hasPTRLoaded = true
            googleKeyPTRValue = settingsPTRValue.googlePTRAPIKey
            microsoftKeyPTRValue = settingsPTRValue.microsoftPTRAPIKey
            microsoftRegionPTRValue = settingsPTRValue.microsoftPTRRegion
            aiEndpointPTRValue = settingsPTRValue.aiPTREndpoint
            aiKeyPTRValue = settingsPTRValue.aiPTRAPIKey
            aiModelPTRValue = settingsPTRValue.aiPTRModel
            newsEndpointPTRValue = settingsPTRValue.newsPTREndpoint
            newsKeyPTRValue = settingsPTRValue.newsPTRAPIKey
            preferCloudPTRValue = settingsPTRValue.preferPTRCloudTranslation
            ocrProviderPTRValue = settingsPTRValue.ocrPTRProvider
        }
        .onDisappear {
            savePTR()
        }
    }

    private func serviceFieldPTR(
        titlePTRValue: String,
        textPTRValue: Binding<String>,
        isSecurePTRValue: Bool,
        placeholderPTRValue: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(verbatim: titlePTRValue)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            Group {
                if isSecurePTRValue {
                    SecureField(text: textPTRValue) {
                        Text(verbatim: placeholderPTRValue)
                    }
                } else {
                    TextField(text: textPTRValue) {
                        Text(verbatim: placeholderPTRValue)
                    }
                }
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .font(.system(size: 14))
            .foregroundStyle(palettePTRValue.primaryTextPTR)
            .padding(.horizontal, 10)
            .frame(height: 38)
            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
        .padding(14)
    }

    private func toggleRowPTR(titlePTRValue: String, subtitlePTRValue: String, isOnPTRValue: Binding<Bool>) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Text(verbatim: subtitlePTRValue)
                    .font(.system(size: 10))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            }
            Spacer()
            Toggle("", isOn: isOnPTRValue)
                .labelsHidden()
                .tint(palettePTRValue.actionPTR)
                .scaleEffect(0.85)
        }
        .padding(14)
    }

    private func savePTR() {
        settingsPTRValue.googlePTRAPIKey = googleKeyPTRValue
        settingsPTRValue.microsoftPTRAPIKey = microsoftKeyPTRValue
        settingsPTRValue.microsoftPTRRegion = microsoftRegionPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        settingsPTRValue.aiPTREndpoint = aiEndpointPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        settingsPTRValue.aiPTRAPIKey = aiKeyPTRValue
        settingsPTRValue.aiPTRModel = aiModelPTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? "gpt-4o-mini"
            : aiModelPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        settingsPTRValue.newsPTREndpoint = newsEndpointPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        settingsPTRValue.newsPTRAPIKey = newsKeyPTRValue
        settingsPTRValue.ocrPTRProvider = ocrProviderPTRValue
        settingsPTRValue.preferPTRCloudTranslation = preferCloudPTRValue
        appModelPTRValue.showPTRBanner("服务配置已保存")
    }
}

struct DeviceDetailsPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var subscriptionPTRValue: SubscriptionPTRManager
    @EnvironmentObject private var networkPTRValue: NetworkPTRMonitor
    @Environment(\.ptrPalette) private var palettePTRValue

    private var versionPTRValue: String {
        let versionPTRValue = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let buildPTRValue = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(versionPTRValue) (\(buildPTRValue))"
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "设备详情", showsPTRBack: true)
            ScrollView {
                VStack(spacing: 18) {
                    PTRSettingsGroup(titlePTRValue: "本机信息") {
                        detailRowPTR("设备", UIDevice.current.model)
                        PTRSettingsDivider()
                        detailRowPTR("设备名称", UIDevice.current.name)
                        PTRSettingsDivider()
                        detailRowPTR("系统版本", "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)")
                        PTRSettingsDivider()
                        detailRowPTR("应用版本", versionPTRValue)
                        PTRSettingsDivider()
                        detailRowPTR("Bundle ID", Bundle.main.bundleIdentifier ?? "-")
                        PTRSettingsDivider()
                        detailRowPTR("设备标识", UIDevice.current.identifierForVendor?.uuidString ?? "不可用")
                    }
                    PTRSettingsGroup(titlePTRValue: "运行状态") {
                        detailRowPTR("网络", networkPTRValue.connectionPTRDescription)
                        PTRSettingsDivider()
                        detailRowPTR("订阅状态", subscriptionPTRValue.isPTRPro ? "会员" : "免费版")
                        PTRSettingsDivider()
                        detailRowPTR("翻译记录", "\(settingsPTRValue.downloadedPTRLanguageCodes.count) 个离线语言包")
                        PTRSettingsDivider()
                        detailRowPTR("登录状态", "无需账号登录")
                    }
                    Text(verbatim: "本应用不创建账号，也不要求登录。设备信息仅用于在本机展示，不会上传。")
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

    private func detailRowPTR(_ titlePTRValue: String, _ valuePTRValue: String) -> some View {
        HStack(alignment: .top) {
            Text(verbatim: titlePTRValue)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            Spacer()
            Text(verbatim: valuePTRValue)
                .font(.system(size: 13))
                .foregroundStyle(palettePTRValue.primaryTextPTR)
                .multilineTextAlignment(.trailing)
                .textSelection(.enabled)
        }
        .padding(14)
    }
}

struct TermsPrivacyPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @Environment(\.ptrPalette) private var palettePTRValue

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "条款与隐私", showsPTRBack: true)
            ScrollView {
                VStack(spacing: 18) {
                    PTRSettingsGroup(titlePTRValue: "条款") {
                        termsRowPTR(
                            titlePTRValue: "服务条款",
                            subtitlePTRValue: "Apple 标准最终用户许可协议",
                            actionPTRValue: {
                                if let urlPTRValue = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/") {
                                    appModelPTRValue.safariPTRURL = urlPTRValue
                                }
                            }
                        )
                        PTRSettingsDivider()
                        termsRowPTR(
                            titlePTRValue: "隐私政策",
                            subtitlePTRValue: "了解我们如何处理数据",
                            actionPTRValue: {
                                if let urlPTRValue = URL(string: "https://einse.net/suishenfanyiqi/privacy.html") {
                                    appModelPTRValue.safariPTRURL = urlPTRValue
                                }
                            }
                        )
                        PTRSettingsDivider()
                        termsRowPTR(
                            titlePTRValue: "隐私设置",
                            subtitlePTRValue: "管理分析与个性化选项",
                            actionPTRValue: {
                                appModelPTRValue.pushPTR(.settingsPagePTR(.privacySettingsPTR))
                            }
                        )
                    }
                    PTRCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(verbatim: "数据说明")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(palettePTRValue.primaryTextPTR)
                            Text(verbatim: "翻译记录、收藏与偏好设置保存在本机。只有当你在“服务与密钥”中配置了云端服务后，翻译内容才会发送给对应的服务商完成翻译；密钥保存在系统钥匙串中。应用不需要账号登录，也不会上传通讯录、相册或其他无关数据。")
                                .font(.system(size: 12))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }

    private func termsRowPTR(titlePTRValue: String, subtitlePTRValue: String, actionPTRValue: @escaping () -> Void) -> some View {
        Button(action: actionPTRValue) {
            PTRSettingsRow(
                systemPTRImage: "doc.text",
                titlePTRValue: titlePTRValue,
                subtitlePTRValue: subtitlePTRValue,
                showsPTRChevron: true
            ) { EmptyView() }
        }
        .buttonStyle(.plain)
    }
}

struct PrivacySettingsPTRScreen: View {
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.ptrPalette) private var palettePTRValue

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "隐私设置", showsPTRBack: true)
            ScrollView {
                VStack(spacing: 18) {
                    PTRSettingsGroup(titlePTRValue: "数据与个性化") {
                        toggleRowPTR(
                            iconPTRValue: "chart.bar",
                            titlePTRValue: "分享分析数据",
                            subtitlePTRValue: "帮助改进应用体验",
                            bindingPTRValue: $settingsPTRValue.sharePTRAnalyticsEnabled
                        )
                        PTRSettingsDivider()
                        toggleRowPTR(
                            iconPTRValue: "megaphone",
                            titlePTRValue: "个性化广告",
                            subtitlePTRValue: "根据兴趣展示相关内容",
                            bindingPTRValue: $settingsPTRValue.personalizedPTRAdsEnabled
                        )
                        PTRSettingsDivider()
                        toggleRowPTR(
                            iconPTRValue: "speedometer",
                            titlePTRValue: "分享性能数据",
                            subtitlePTRValue: "发送崩溃与性能诊断",
                            bindingPTRValue: $settingsPTRValue.sharePTRPerformanceEnabled
                        )
                    }
                    Text(verbatim: "本应用未接入账号系统，以上选项保存在本机，不会与账号同步。")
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

    private func toggleRowPTR(
        iconPTRValue: String,
        titlePTRValue: String,
        subtitlePTRValue: String,
        bindingPTRValue: Binding<Bool>
    ) -> some View {
        PTRSettingsRow(
            systemPTRImage: iconPTRValue,
            titlePTRValue: titlePTRValue,
            subtitlePTRValue: subtitlePTRValue
        ) {
            Toggle("", isOn: bindingPTRValue)
                .labelsHidden()
                .tint(palettePTRValue.actionPTR)
                .scaleEffect(0.85)
        }
    }
}

struct KeyboardGuidePTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @Environment(\.ptrPalette) private var palettePTRValue

    private let stepsPTRValue: [(String, String, String)] = [
        ("keyboard", "打开系统设置", "进入「设置」，找到「通用」。"),
        ("keyboard.badge.ellipsis", "选择键盘", "点击「键盘」→「键盘」→「添加新键盘」。"),
        ("checkmark.seal", "启用随身翻译器键盘", "在列表中选择「随身翻译器」，并允许完全访问。"),
        ("gearshape.2", "开始使用", "在任意输入框中切换键盘，即可使用翻译能力。")
    ]

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "键盘使用指南", showsPTRBack: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    PTRCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(verbatim: "在任意 App 中直接翻译")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(palettePTRValue.primaryTextPTR)
                            Text(verbatim: "随身翻译器键盘可以把你输入的内容即时翻译成目标语言。")
                                .font(.system(size: 12))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            Text(verbatim: "当前构建未包含键盘扩展，本页作为启用流程说明。")
                                .font(.system(size: 11))
                                .foregroundStyle(palettePTRValue.warningPTR)
                        }
                    }
                    VStack(spacing: 12) {
                        ForEach(Array(stepsPTRValue.enumerated()), id: \.offset) { indexPTRValue, stepPTRValue in
                            HStack(alignment: .top, spacing: 12) {
                                ZStack {
                                    Circle()
                                        .fill(palettePTRValue.actionPTR.opacity(0.12))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: stepPTRValue.0)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(palettePTRValue.actionPTR)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(verbatim: "第 \(indexPTRValue + 1) 步 · \(stepPTRValue.1)")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                                    Text(verbatim: stepPTRValue.2)
                                        .font(.system(size: 12))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(14)
                            .background(palettePTRValue.pureBackgroundPTR)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                    }
                    PTRPrimaryButton(titlePTRValue: "打开系统设置", systemPTRImage: "gear") {
                        if let urlPTRValue = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(urlPTRValue)
                        }
                    }
                    Button {
                        appModelPTRValue.presentPTRPaywall(.keyboardPTR)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "crown")
                            Text(verbatim: "解锁键盘高级功能")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(palettePTRValue.colorPTR(.actionOrangePTR))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                        .background(palettePTRValue.colorPTR(.actionOrangePTR).opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }
}

struct SiriShortcutsPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @Environment(\.ptrPalette) private var palettePTRValue

    private struct ShortcutPTR: Identifiable {
        let id: String
        let titlePTRValue: String
        let detailPTRValue: String
        let phrasePTRValue: String
        let iconPTRValue: String
        let actionPTRValue: () -> Void
    }

    private var shortcutsPTRValue: [ShortcutPTR] {
        [
            ShortcutPTR(id: "text", titlePTRValue: "文本翻译", detailPTRValue: "打开文本翻译页面", phrasePTRValue: "“用随身翻译器翻译一段文字”", iconPTRValue: "text.bubble") {
                appModelPTRValue.navigatePTR(to: .translatePTR)
            },
            ShortcutPTR(id: "camera", titlePTRValue: "相机翻译", detailPTRValue: "打开相机取景页", phrasePTRValue: "“用随身翻译器拍照翻译”", iconPTRValue: "camera") {
                appModelPTRValue.navigatePTR(to: .cameraPTR)
            },
            ShortcutPTR(id: "conversation", titlePTRValue: "对话翻译", detailPTRValue: "开始双向语音对话", phrasePTRValue: "“开始随身翻译器对话”", iconPTRValue: "person.2.wave.2") {
                appModelPTRValue.navigatePTR(to: .conversationPTR)
            },
            ShortcutPTR(id: "history", titlePTRValue: "历史记录", detailPTRValue: "查看已保存的翻译", phrasePTRValue: "“查看随身翻译器历史”", iconPTRValue: "clock.arrow.circlepath") {
                appModelPTRValue.navigatePTR(to: .historyPTR)
            }
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "Siri 快捷指令", showsPTRBack: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(verbatim: "在「快捷指令」App 中搜索“随身翻译器”，或直接对 Siri 说出下面的短语。")
                        .font(.system(size: 12))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        .padding(.horizontal, 4)
                    ForEach(shortcutsPTRValue) { shortcutPTRValue in
                        Button(action: shortcutPTRValue.actionPTRValue) {
                            HStack(spacing: 12) {
                                Image(systemName: shortcutPTRValue.iconPTRValue)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.actionPTR)
                                    .frame(width: 42, height: 42)
                                    .background(palettePTRValue.actionPTR.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(verbatim: shortcutPTRValue.titlePTRValue)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                                    Text(verbatim: shortcutPTRValue.detailPTRValue)
                                        .font(.system(size: 11))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                    Text(verbatim: shortcutPTRValue.phrasePTRValue)
                                        .font(.system(size: 11))
                                        .foregroundStyle(palettePTRValue.actionPTR)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                            }
                            .padding(14)
                            .background(palettePTRValue.pureBackgroundPTR)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }
}

struct AboutPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @Environment(\.ptrPalette) private var palettePTRValue

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "关于", showsPTRBack: true)
            ScrollView {
                VStack(spacing: 18) {
                    VStack(spacing: 10) {
                        Image(systemName: "character.bubble.fill")
                            .font(.system(size: 46, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 92, height: 92)
                            .background(
                                LinearGradient(
                                    colors: [palettePTRValue.actionPTR, palettePTRValue.colorPTR(.actionIndigoPTR)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        Text(verbatim: "随身翻译器")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                        Text(verbatim: "版本 \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")")
                            .font(.system(size: 12))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    PTRCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(verbatim: "随身翻译器是一款无需账号登录的多模态翻译应用。文本、相机、AR、语音与对话翻译均可在本机完成基础能力；配置云端服务后可获得更完整的翻译与 AI 体验。")
                                .font(.system(size: 13))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                .fixedSize(horizontal: false, vertical: true)
                            Text(verbatim: "内置离线词典覆盖常用短语与词汇，云端服务凭据由使用者自行提供。")
                                .font(.system(size: 12))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        }
                    }
                    PTRSettingsGroup(titlePTRValue: "更多") {
                        Button {
                            if let urlPTRValue = URL(string: "https://einse.net/suishenfanyiqi/privacy.html") {
                                appModelPTRValue.safariPTRURL = urlPTRValue
                            }
                        } label: {
                            PTRSettingsRow(
                                systemPTRImage: "hand.raised",
                                titlePTRValue: "隐私政策",
                                showsPTRChevron: true
                            ) { EmptyView() }
                        }
                        .buttonStyle(.plain)
                        PTRSettingsDivider()
                        Button {
                            appModelPTRValue.pushPTR(.settingsPagePTR(.deviceDetailsPTR))
                        } label: {
                            PTRSettingsRow(
                                systemPTRImage: "iphone",
                                titlePTRValue: "设备详情",
                                showsPTRChevron: true
                            ) { EmptyView() }
                        }
                        .buttonStyle(.plain)
                    }
                    Text(verbatim: "采用系统框架与内置词典构建，感谢所有开源与系统能力的贡献者。")
                        .font(.system(size: 10))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }
}
