// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI
import UIKit

struct PTRSettingsGroup<ContentPTRValue: View>: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    let titlePTRValue: String
    @ViewBuilder var contentPTRValue: () -> ContentPTRValue

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: titlePTRValue)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                .padding(.leading, 4)
            VStack(spacing: 0) {
                contentPTRValue()
            }
            .background(palettePTRValue.pureBackgroundPTR)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }
}

struct PTRSettingsDivider: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    var body: some View {
        Divider()
            .background(palettePTRValue.separatorPTR.opacity(0.5))
            .padding(.leading, 56)
    }
}

struct SettingsPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @EnvironmentObject private var subscriptionPTRValue: SubscriptionPTRManager
    @EnvironmentObject private var networkPTRValue: NetworkPTRMonitor
    @Environment(\.ptrPalette) private var palettePTRValue
    @State private var confirmingPTRClear = false

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "设置", showsPTRMenu: true)
            ScrollView {
                VStack(spacing: 18) {
                    membershipGroupPTR
                    translationGroupPTR
                    appearanceGroupPTR
                    dataGroupPTR
                    supportGroupPTR
                    footerPTR
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 30)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
        .confirmationDialog("清空历史记录", isPresented: $confirmingPTRClear, titleVisibility: .visible) {
            Button("清空历史", role: .destructive) {
                Task { _ = await recordsPTRValue.clearPTRHistory() }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text(verbatim: "收藏的记录会保留。")
        }
    }

    private var membershipGroupPTR: some View {
        PTRSettingsGroup(titlePTRValue: "会员") {
            Button {
                if subscriptionPTRValue.isPTRPro {
                    appModelPTRValue.navigatePTR(to: .membershipPTR)
                } else {
                    appModelPTRValue.presentPTRPaywall(.membershipPTR)
                }
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "crown",
                    titlePTRValue: subscriptionPTRValue.isPTRPro ? "会员已开通" : "升级会员",
                    subtitlePTRValue: subscriptionPTRValue.isPTRPro
                        ? "感谢支持，全部高级功能已解锁"
                        : "无限翻译、AI 能力与语音对话",
                    tintPTRValue: palettePTRValue.colorPTR(.actionOrangePTR),
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                Task { await subscriptionPTRValue.restorePTRPurchases() }
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "arrow.clockwise",
                    titlePTRValue: "恢复购买",
                    subtitlePTRValue: subscriptionPTRValue.statusPTRMessage,
                    showsPTRChevron: false
                ) {
                    if subscriptionPTRValue.isLoadingPTRValue {
                        ProgressView().controlSize(.small)
                    }
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var translationGroupPTR: some View {
        PTRSettingsGroup(titlePTRValue: "翻译") {
            Button {
                appModelPTRValue.pushPTR(.languagePTR(isSource: true))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "character.book.closed",
                    titlePTRValue: "翻译语言",
                    subtitlePTRValue: "\(settingsPTRValue.sourcePTRLanguage.displayPTRName) → \(settingsPTRValue.targetPTRLanguage.displayPTRName)",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ptr.settings.languages")
            PTRSettingsDivider()
            Button {
                appModelPTRValue.isModelSheetPTRPresented = true
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "cpu",
                    titlePTRValue: "选择翻译模型",
                    subtitlePTRValue: settingsPTRValue.translationPTRModel,
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.offlineLanguagesPTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "arrow.down.circle",
                    titlePTRValue: "离线语言包",
                    subtitlePTRValue: "已下载 \(settingsPTRValue.downloadedPTRLanguageCodes.count) 个语言",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            settingToggleRowPTR(
                iconPTRValue: "brain",
                titlePTRValue: "AI 语境化",
                subtitlePTRValue: "显示含义、词典、同义词与例句",
                bindingPTRValue: $settingsPTRValue.isPTRAIContextualizationEnabled
            )
            PTRSettingsDivider()
            settingToggleRowPTR(
                iconPTRValue: "textformat.abc",
                titlePTRValue: "AI 音译",
                subtitlePTRValue: "在译文下方显示发音提示",
                bindingPTRValue: $settingsPTRValue.isPTRAITransliterationEnabled
            )
            PTRSettingsDivider()
            settingToggleRowPTR(
                iconPTRValue: "waveform",
                titlePTRValue: "AI 语音",
                subtitlePTRValue: "使用更自然的语音朗读",
                bindingPTRValue: $settingsPTRValue.isPTRAIVoicesEnabled
            )
            PTRSettingsDivider()
            settingToggleRowPTR(
                iconPTRValue: "character.phonetic",
                titlePTRValue: "普通音译",
                subtitlePTRValue: "与 AI 音译联动，关闭时 AI 音译也会关闭",
                bindingPTRValue: $settingsPTRValue.isPTRTransliterationEnabled
            )
            PTRSettingsDivider()
            settingToggleRowPTR(
                iconPTRValue: "speaker.wave.2",
                titlePTRValue: "音效",
                subtitlePTRValue: "按钮与操作提示音",
                bindingPTRValue: $settingsPTRValue.soundEffectsPTREnabled
            )
            PTRSettingsDivider()
            settingToggleRowPTR(
                iconPTRValue: "bell",
                titlePTRValue: "通知",
                subtitlePTRValue: "接收学习提醒与订阅通知",
                bindingPTRValue: $settingsPTRValue.pushPTRNotificationsEnabled
            )
        }
    }

    private var appearanceGroupPTR: some View {
        PTRSettingsGroup(titlePTRValue: "外观与体验") {
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.themePTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "paintpalette",
                    titlePTRValue: "主题",
                    subtitlePTRValue: settingsPTRValue.themePTRIdentifier == ThemePTRPalette.tangerinePTRIdentifier ? "橘韵" : "经典蓝",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ptr.settings.theme")
            PTRSettingsDivider()
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.appIconPTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "app.dashed",
                    titlePTRValue: "应用图标",
                    subtitlePTRValue: "选择喜欢的图标样式",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ptr.settings.appIcon")
            PTRSettingsDivider()
            settingToggleRowPTR(
                iconPTRValue: "photo.on.rectangle",
                titlePTRValue: "保存拍摄到相册",
                subtitlePTRValue: "相机拍摄后自动保存照片",
                bindingPTRValue: $settingsPTRValue.savePTRCameraToLibrary
            )
            PTRSettingsDivider()
            settingToggleRowPTR(
                iconPTRValue: "clock.arrow.circlepath",
                titlePTRValue: "显示最近记录",
                subtitlePTRValue: "在首页和翻译页显示最近记录",
                bindingPTRValue: $settingsPTRValue.isPTRShowRecentsEnabled
            )
        }
    }

    private var dataGroupPTR: some View {
        PTRSettingsGroup(titlePTRValue: "数据与隐私") {
            Button {
                confirmingPTRClear = true
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "trash",
                    titlePTRValue: "清空历史",
                    subtitlePTRValue: "保留收藏记录",
                    tintPTRValue: palettePTRValue.colorPTR(.actionRedPTR),
                    showsPTRChevron: false
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                exportPTRAll()
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "square.and.arrow.up",
                    titlePTRValue: "导出全部译文",
                    subtitlePTRValue: "生成 PDF 并分享",
                    showsPTRChevron: false
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                appModelPTRValue.navigatePTR(to: .newsPTR)
                appModelPTRValue.pushPTR(.newsChannelsPTR)
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "newspaper",
                    titlePTRValue: "新闻频道",
                    subtitlePTRValue: "管理新闻阅读的频道来源",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.privacySettingsPTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "hand.raised",
                    titlePTRValue: "隐私设置",
                    subtitlePTRValue: "分析、个性化广告与性能数据",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ptr.settings.privacy")
            PTRSettingsDivider()
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.termsPrivacyPTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "doc.text",
                    titlePTRValue: "条款与隐私",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.serviceConfigPTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "key",
                    titlePTRValue: "服务与密钥",
                    subtitlePTRValue: "配置翻译、AI、OCR 与新闻服务",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
        }
    }

    private var supportGroupPTR: some View {
        PTRSettingsGroup(titlePTRValue: "支持与关于") {
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.keyboardGuidePTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "keyboard",
                    titlePTRValue: "键盘使用指南",
                    subtitlePTRValue: "了解如何启用随身翻译器键盘",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.siriShortcutsPTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "square.2.layers.3d",
                    titlePTRValue: "Siri 快捷指令",
                    subtitlePTRValue: "用一句话打开翻译与相机",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.faceTimePTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "person.wave.2",
                    titlePTRValue: "通话翻译",
                    subtitlePTRValue: "FaceTime / SharePlay 场景",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ptr.settings.faceTime")
            PTRSettingsDivider()
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.deviceDetailsPTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "iphone",
                    titlePTRValue: "设备详情",
                    subtitlePTRValue: "系统版本、网络与订阅状态",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                sharePTRApp()
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "square.and.arrow.up.on.square",
                    titlePTRValue: "分享 App",
                    showsPTRChevron: false
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                appModelPTRValue.requestPTRReview()
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "star",
                    titlePTRValue: "评分",
                    subtitlePTRValue: "喜欢的话给我们一个好评",
                    showsPTRChevron: false
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
            PTRSettingsDivider()
            Button {
                appModelPTRValue.pushPTR(.settingsPagePTR(.aboutPTR))
            } label: {
                PTRSettingsRow(
                    systemPTRImage: "info.circle",
                    titlePTRValue: "关于",
                    showsPTRChevron: true
                ) { EmptyView() }
            }
            .buttonStyle(.plain)
        }
    }

    private var footerPTR: some View {
        VStack(spacing: 6) {
            Text(verbatim: "随身翻译器")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
            Text(verbatim: "版本 \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")")
                .font(.system(size: 10))
                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
            Text(verbatim: "无需账号登录，翻译数据保存在本机")
                .font(.system(size: 10))
                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private func settingToggleRowPTR(
        iconPTRValue: String,
        titlePTRValue: String,
        subtitlePTRValue: String,
        bindingPTRValue: Binding<Bool>
    ) -> some View {
        PTRSettingsRow(
            systemPTRImage: iconPTRValue,
            titlePTRValue: titlePTRValue,
            subtitlePTRValue: subtitlePTRValue,
            showsPTRChevron: false
        ) {
            Toggle("", isOn: bindingPTRValue)
                .labelsHidden()
                .tint(palettePTRValue.actionPTR)
                .scaleEffect(0.85)
        }
    }

    private func exportPTRAll() {
        guard !recordsPTRValue.historyPTRRecords.isEmpty else {
            appModelPTRValue.showPTRBanner("还没有可导出的记录", isErrorPTRValue: true)
            return
        }
        guard let urlPTRValue = PDFPTRExporter.makePTRPDF(
            groupsPTRValue: PDFPTRExporter.groupPTRRecords(recordsPTRValue.historyPTRRecords),
            filePTRName: "随身翻译器-全部译文"
        ) else {
            appModelPTRValue.showPTRBanner("导出失败，请稍后重试", isErrorPTRValue: true)
            return
        }
        appModelPTRValue.presentPTRShare([urlPTRValue])
    }

    private func sharePTRApp() {
        let textPTRValue = "随身翻译器：跨语言沟通，一部手机就够了。"
        if let urlPTRValue = URL(string: "https://apps.apple.com/app/id6842825000") {
            appModelPTRValue.presentPTRShare([textPTRValue, urlPTRValue])
        } else {
            appModelPTRValue.presentPTRShare([textPTRValue])
        }
    }
}

struct SettingsDetailPTRScreen: View {
    let pagePTRValue: SettingsPTRPage

    var body: some View {
        switch pagePTRValue {
        case .themePTR:
            ThemeSettingsPTRScreen()
        case .appIconPTR:
            AppIconSettingsPTRScreen()
        case .offlineLanguagesPTR:
            OfflineLanguagesPTRScreen()
        case .deviceDetailsPTR:
            DeviceDetailsPTRScreen()
        case .termsPrivacyPTR:
            TermsPrivacyPTRScreen()
        case .privacySettingsPTR:
            PrivacySettingsPTRScreen()
        case .serviceConfigPTR:
            ServiceConfigPTRScreen()
        case .keyboardGuidePTR:
            KeyboardGuidePTRScreen()
        case .siriShortcutsPTR:
            SiriShortcutsPTRScreen()
        case .faceTimePTR:
            FaceTimeConfigPTRScreen()
        case .aboutPTR:
            AboutPTRScreen()
        }
    }
}

struct ThemeSettingsPTRScreen: View {
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @Environment(\.ptrPalette) private var palettePTRValue
    @Namespace private var appearanceNamespacePTR

    private struct ThemeChoicePTR: Identifiable {
        let id: String
        let namePTRValue: String
        let detailPTRValue: String
        let colorsPTRValue: [Color]
    }

    private var themesPTRValue: [ThemeChoicePTR] {
        [
            ThemeChoicePTR(
                id: ThemePTRPalette.defaultPTRIdentifier,
                namePTRValue: "经典蓝",
                detailPTRValue: "清爽、可信赖的默认主题",
                colorsPTRValue: [Color(ptrHexPTRValue: "#007AFF"), Color(ptrHexPTRValue: "#6155F5"), Color(ptrHexPTRValue: "#F2F2F7")]
            ),
            ThemeChoicePTR(
                id: ThemePTRPalette.tangerinePTRIdentifier,
                namePTRValue: "橘韵",
                detailPTRValue: "温暖、有活力的橙色主题",
                colorsPTRValue: [Color(ptrHexPTRValue: "#FF8D28"), Color(ptrHexPTRValue: "#FFC14D"), Color(ptrHexPTRValue: "#FAF0E8")]
            )
        ]
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "主题", showsPTRBack: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    PTRSettingsGroup(titlePTRValue: "主题配色") {
                        ForEach(Array(themesPTRValue.enumerated()), id: \.element.id) { indexPTRValue, themePTRValue in
                            themeRowPTR(themePTRValue)
                            if indexPTRValue < themesPTRValue.count - 1 {
                                PTRSettingsDivider()
                            }
                        }
                    }
                    PTRSettingsGroup(titlePTRValue: "外观模式") {
                        VStack(spacing: 12) {
                            PTRSegmentControl(
                                itemsPTRValue: AppPTRSettings.PTRAppearanceMode.allCases.map(\.displayPTRName),
                                selectionPTRValue: Binding(
                                    get: {
                                        AppPTRSettings.PTRAppearanceMode.allCases.firstIndex(of: settingsPTRValue.appearancePTRMode) ?? 0
                                    },
                                    set: { settingsPTRValue.appearancePTRMode = AppPTRSettings.PTRAppearanceMode.allCases[$0] }
                                ),
                                namespacePTRValue: appearanceNamespacePTR
                            )
                            Text(verbatim: "外观模式独立于主题，可跟随系统或手动切换。")
                                .font(.system(size: 11))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(14)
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

    private func themeRowPTR(_ themePTRValue: ThemeChoicePTR) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                settingsPTRValue.themePTRIdentifier = themePTRValue.id
            }
        } label: {
            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    ForEach(Array(themePTRValue.colorsPTRValue.enumerated()), id: \.offset) { _, colorPTRValue in
                        Circle()
                            .fill(colorPTRValue)
                            .frame(width: 22, height: 22)
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: themePTRValue.namePTRValue)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                    Text(verbatim: themePTRValue.detailPTRValue)
                        .font(.system(size: 11))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                }
                Spacer()
                if settingsPTRValue.themePTRIdentifier == themePTRValue.id {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(palettePTRValue.actionPTR)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("ptr.theme.\(themePTRValue.id)")
    }
}

struct AppIconSettingsPTRScreen: View {
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @Environment(\.ptrPalette) private var palettePTRValue

    private struct IconChoicePTR: Identifiable {
        let id: String
        let bundlePTRName: String?
        let titlePTRValue: String
        let startPTRColor: Color
        let endPTRColor: Color
    }

    private var choicesPTRValue: [IconChoicePTR] {
        [
            IconChoicePTR(id: "default", bundlePTRName: nil, titlePTRValue: "默认", startPTRColor: palettePTRValue.actionPTR, endPTRColor: palettePTRValue.colorPTR(.actionIndigoPTR)),
            IconChoicePTR(id: "AppIconAmber", bundlePTRName: "AppIconAmber", titlePTRValue: "琥珀", startPTRColor: Color(ptrHexPTRValue: "#FF8D28"), endPTRColor: Color(ptrHexPTRValue: "#FFC14D")),
            IconChoicePTR(id: "AppIconCoral", bundlePTRName: "AppIconCoral", titlePTRValue: "珊瑚", startPTRColor: Color(ptrHexPTRValue: "#FF5E7A"), endPTRColor: Color(ptrHexPTRValue: "#FF9A8B")),
            IconChoicePTR(id: "AppIconMint", bundlePTRName: "AppIconMint", titlePTRValue: "薄荷", startPTRColor: Color(ptrHexPTRValue: "#0FA968"), endPTRColor: Color(ptrHexPTRValue: "#4BD99A")),
            IconChoicePTR(id: "AppIconIndigo", bundlePTRName: "AppIconIndigo", titlePTRValue: "靛蓝", startPTRColor: Color(ptrHexPTRValue: "#4F46E5"), endPTRColor: Color(ptrHexPTRValue: "#8B7CF8")),
            IconChoicePTR(id: "AppIconMidnight", bundlePTRName: "AppIconMidnight", titlePTRValue: "午夜", startPTRColor: Color(ptrHexPTRValue: "#121826"), endPTRColor: Color(ptrHexPTRValue: "#33415C")),
            IconChoicePTR(id: "AppIconLavender", bundlePTRName: "AppIconLavender", titlePTRValue: "薰衣草", startPTRColor: Color(ptrHexPTRValue: "#8E44AD"), endPTRColor: Color(ptrHexPTRValue: "#D291EE"))
        ]
    }

    private let columnsPTRValue = [
        GridItem(.adaptive(minimum: 96), spacing: 14)
    ]

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "应用图标", showsPTRBack: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(verbatim: "选择后立即生效，也可以随时切换回默认图标。")
                        .font(.system(size: 12))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    LazyVGrid(columns: columnsPTRValue, spacing: 16) {
                        ForEach(choicesPTRValue) { choicePTRValue in
                            Button {
                                selectPTR(choicePTRValue)
                            } label: {
                                VStack(spacing: 8) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                                            .fill(
                                                LinearGradient(
                                                    colors: [choicePTRValue.startPTRColor, choicePTRValue.endPTRColor],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: 88, height: 88)
                                        Image(systemName: "character.bubble.fill")
                                            .font(.system(size: 38, weight: .semibold))
                                            .foregroundStyle(.white)
                                        if selectedPTRID == choicePTRValue.id {
                                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                                .stroke(.white, lineWidth: 3)
                                                .frame(width: 88, height: 88)
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 20))
                                                .foregroundStyle(.white)
                                                .background(
                                                    Circle().fill(palettePTRValue.actionPTR)
                                                        .frame(width: 22, height: 22)
                                                )
                                                .offset(x: 32, y: 32)
                                        }
                                    }
                                    Text(verbatim: choicePTRValue.titlePTRValue)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("ptr.appicon.\(choicePTRValue.id)")
                        }
                    }
                    Text(verbatim: "系统可能会在切换图标时显示确认提示。若切换失败，请稍后重试。")
                        .font(.system(size: 11))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        .padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }

    private var selectedPTRID: String {
        settingsPTRValue.alternatePTRIconName.isEmpty ? "default" : settingsPTRValue.alternatePTRIconName
    }

    private func selectPTR(_ choicePTRValue: IconChoicePTR) {
        guard UIApplication.shared.supportsAlternateIcons else {
            appModelPTRValue.showPTRBanner("此设备不支持更换应用图标", isErrorPTRValue: true)
            return
        }
        UIApplication.shared.setAlternateIconName(choicePTRValue.bundlePTRName) { errorPTRValue in
            Task { @MainActor in
                if errorPTRValue == nil {
                    settingsPTRValue.alternatePTRIconName = choicePTRValue.bundlePTRName ?? ""
                    appModelPTRValue.showPTRBanner("应用图标已更新")
                } else {
                    appModelPTRValue.showPTRBanner("更换图标失败，请稍后重试", isErrorPTRValue: true)
                }
            }
        }
    }
}

struct OfflineLanguagesPTRScreen: View {
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @Environment(\.ptrPalette) private var palettePTRValue
    @State private var downloadingPTRCodes: Set<String> = []

    private var languagesPTRValue: [LanguagePTRValue] {
        LanguagePTRCatalog.allPTRLanguages.filter { $0.supportsPTROffline || settingsPTRValue.downloadedPTRLanguageCodes.contains($0.codePTRValue) }
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "离线语言包", subtitlePTRValue: "端上词典无需网络即可翻译", showsPTRBack: true)
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(languagesPTRValue) { languagePTRValue in
                        HStack(spacing: 12) {
                            Image(systemName: "character.bubble")
                                .foregroundStyle(palettePTRValue.actionPTR)
                                .frame(width: 30, height: 30)
                                .background(palettePTRValue.actionPTR.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(verbatim: languagePTRValue.namePTRChinese)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                                Text(verbatim: languagePTRValue.namePTREnglish)
                                    .font(.system(size: 11))
                                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            }
                            Spacer()
                            if downloadingPTRCodes.contains(languagePTRValue.codePTRValue) {
                                ProgressView().controlSize(.mini)
                            } else if settingsPTRValue.downloadedPTRLanguageCodes.contains(languagePTRValue.codePTRValue) {
                                Button {
                                    settingsPTRValue.downloadedPTRLanguageCodes.removeAll { $0 == languagePTRValue.codePTRValue }
                                    appModelPTRValue.showPTRBanner("已删除 \(languagePTRValue.namePTRChinese)离线包")
                                } label: {
                                    Label("删除", systemImage: "trash")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                }
                                .buttonStyle(.plain)
                            } else if languagePTRValue.supportsPTROffline {
                                Button {
                                    downloadPTR(languagePTRValue)
                                } label: {
                                    Label("下载", systemImage: "arrow.down.circle")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(palettePTRValue.actionPTR)
                                }
                                .buttonStyle(.plain)
                            } else {
                                Text(verbatim: "需联网")
                                    .font(.system(size: 10))
                                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        if languagePTRValue.id != languagesPTRValue.last?.id {
                            PTRSettingsDivider()
                        }
                    }
                }
                .background(palettePTRValue.pureBackgroundPTR)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }

    private func downloadPTR(_ languagePTRValue: LanguagePTRValue) {
        guard !downloadingPTRCodes.contains(languagePTRValue.codePTRValue) else { return }
        downloadingPTRCodes.insert(languagePTRValue.codePTRValue)
        Task {
            try? await Task.sleep(nanoseconds: 900_000_000)
            if !settingsPTRValue.downloadedPTRLanguageCodes.contains(languagePTRValue.codePTRValue) {
                settingsPTRValue.downloadedPTRLanguageCodes.append(languagePTRValue.codePTRValue)
            }
            downloadingPTRCodes.remove(languagePTRValue.codePTRValue)
            appModelPTRValue.showPTRBanner("\(languagePTRValue.namePTRChinese)离线包已就绪")
        }
    }
}
