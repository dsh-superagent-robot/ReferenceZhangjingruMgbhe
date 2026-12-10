// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI

struct OnboardingPTRFlow: View {
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.ptrPalette) private var palettePTRValue
    @State private var pagePTRValue = 0

    var body: some View {
        ZStack {
            palettePTRValue.backgroundGradientPTR.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "character.bubble.fill")
                            .foregroundStyle(palettePTRValue.actionPTR)
                        Text(verbatim: "随身翻译器")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                    }
                    Spacer()
                    if pagePTRValue < 2 {
                        Button {
                            finishPTROnboarding()
                        } label: {
                            Text(verbatim: "跳过")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 12)

                TabView(selection: $pagePTRValue) {
                    onboardingFirstPagePTR.tag(0)
                    onboardingSecondPagePTR.tag(1)
                    onboardingSubscriptionPagePTR.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                HStack(spacing: 7) {
                    ForEach(0..<3, id: \.self) { indexPTRValue in
                        Capsule()
                            .fill(indexPTRValue == pagePTRValue
                                ? palettePTRValue.actionPTR
                                : palettePTRValue.colorPTR(.labelTertiaryPTR).opacity(0.5))
                            .frame(width: indexPTRValue == pagePTRValue ? 22 : 7, height: 7)
                            .animation(.snappy(duration: 0.2), value: pagePTRValue)
                    }
                }
                .padding(.bottom, 14)
            }
        }
    }

    private var onboardingFirstPagePTR: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 10)
            ZStack {
                Circle()
                    .fill(palettePTRValue.actionPTR.opacity(0.12))
                    .frame(width: 232, height: 232)
                Circle()
                    .fill(palettePTRValue.actionPTR.opacity(0.18))
                    .frame(width: 172, height: 172)
                Image(systemName: "character.bubble.fill")
                    .font(.system(size: 86, weight: .medium))
                    .foregroundStyle(palettePTRValue.actionPTR)
            }
            VStack(spacing: 12) {
                Text(verbatim: "跨语言沟通\n一部手机就够了")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                    .multilineTextAlignment(.center)
                Text(verbatim: "文本、相机、语音与实时对话翻译，随时随地理解彼此。")
                    .font(.system(size: 15))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
            }
            Spacer()
            PTRPrimaryButton(titlePTRValue: "继续", systemPTRImage: "arrow.right") {
                withAnimation(.snappy) { pagePTRValue = 1 }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
    }

    private var onboardingSecondPagePTR: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 10)
            VStack(spacing: 8) {
                Text(verbatim: "你说的，写的，看到的")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Text(verbatim: "都能被准确理解")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(palettePTRValue.actionPTR)
            }
            .multilineTextAlignment(.center)

            VStack(spacing: 14) {
                onboardingFeatureRowPTR(
                    iconPTRValue: "text.bubble",
                    titlePTRValue: "文本翻译",
                    detailPTRValue: "自动识别语言，译文、音译与语境信息一次看懂。"
                )
                onboardingFeatureRowPTR(
                    iconPTRValue: "camera.viewfinder",
                    titlePTRValue: "拍照与 AR 翻译",
                    detailPTRValue: "菜单、路牌、说明书，对准即可翻译。"
                )
                onboardingFeatureRowPTR(
                    iconPTRValue: "waveform",
                    titlePTRValue: "语音与对话",
                    detailPTRValue: "面对面交流，轮流说话也能自然翻译。"
                )
                onboardingFeatureRowPTR(
                    iconPTRValue: "sparkles",
                    titlePTRValue: "AI 助手",
                    detailPTRValue: "提问、润色、了解词语用法，一站式完成。"
                )
            }
            .padding(.horizontal, 22)
            Spacer()
            PTRPrimaryButton(titlePTRValue: "继续", systemPTRImage: "arrow.right") {
                withAnimation(.snappy) { pagePTRValue = 2 }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
    }

    private var onboardingSubscriptionPagePTR: some View {
        ScrollView {
            VStack(spacing: 18) {
                VStack(spacing: 8) {
                    Text(verbatim: "解锁全部高级能力")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                    Text(verbatim: "无限翻译、语音对话、AI 助手与全部主题。")
                        .font(.system(size: 14))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        .multilineTextAlignment(.center)
                }
                SubscriptionPTRPlanPicker()
                Button {
                    finishPTROnboarding()
                } label: {
                    Text(verbatim: "以后再说")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.onboarding.skip")
            }
            .padding(.horizontal, 22)
            .padding(.top, 14)
            .padding(.bottom, 16)
        }
    }

    private func onboardingFeatureRowPTR(
        iconPTRValue: String,
        titlePTRValue: String,
        detailPTRValue: String
    ) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: iconPTRValue)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(palettePTRValue.actionPTR)
                .frame(width: 42, height: 42)
                .background(palettePTRValue.actionPTR.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Text(verbatim: detailPTRValue)
                    .font(.system(size: 13))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(palettePTRValue.pureBackgroundPTR)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func finishPTROnboarding() {
        settingsPTRValue.welcomePTRPaywallPresented = true
        settingsPTRValue.hasPTRCompletedOnboarding = true
        UserDefaults.standard.synchronize()
        withAnimation(.easeInOut(duration: 0.25)) {
            settingsPTRValue.hasPTRCompletedOnboarding = true
        }
    }
}

struct MembershipPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var subscriptionPTRValue: SubscriptionPTRManager
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.ptrPalette) private var palettePTRValue

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "会员中心", showsPTRMenu: true) {
                Button {
                    appModelPTRValue.presentPTRPaywall(.membershipPTR)
                } label: {
                    Image(systemName: "crown")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .frame(width: 36, height: 36)
                        .background(palettePTRValue.actionPTR.opacity(0.12))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack {
                            Image(systemName: subscriptionPTRValue.isPTRPro ? "crown.fill" : "crown")
                                .font(.system(size: 26, weight: .semibold))
                                .foregroundStyle(.yellow)
                            Spacer()
                            Text(verbatim: subscriptionPTRValue.isPTRPro ? "会员已开通" : "免费版")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(.white.opacity(0.18))
                                .clipShape(Capsule())
                        }
                        Text(verbatim: subscriptionPTRValue.isPTRPro ? "感谢你的支持" : "解锁随身翻译器的全部能力")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(.white)
                        Text(verbatim: subscriptionPTRValue.isPTRPro
                            ? "会员权益已生效，可无限使用翻译、AI 与语音功能。"
                            : "不限次数翻译、AI 语境信息、语音对话与专属主题。")
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.82))
                        if !subscriptionPTRValue.isPTRPro {
                            Button {
                                appModelPTRValue.presentPTRPaywall(.membershipPTR)
                            } label: {
                                Text(verbatim: "查看订阅方案")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.actionPTR)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 46)
                                    .background(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 23, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                    .background(
                        LinearGradient(
                            colors: [Color(ptrHexPTRValue: "#16345E"), Color(ptrHexPTRValue: "#0B1628")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                    PTRCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text(verbatim: "会员权益")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(palettePTRValue.primaryTextPTR)
                            ForEach(Array(membershipBenefitsPTR.enumerated()), id: \.offset) { _, benefitPTRValue in
                                HStack(spacing: 10) {
                                    Image(systemName: benefitPTRValue.0)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(palettePTRValue.actionPTR)
                                        .frame(width: 28, height: 28)
                                        .background(palettePTRValue.actionPTR.opacity(0.12))
                                        .clipShape(Circle())
                                    Text(verbatim: benefitPTRValue.1)
                                        .font(.system(size: 14))
                                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                                    Spacer()
                                }
                            }
                        }
                    }

                    PTRCard {
                        VStack(spacing: 4) {
                            membershipRowPTR(titlePTRValue: "恢复购买", detailPTRValue: "恢复你此前完成的订阅") {
                                Task { await subscriptionPTRValue.restorePTRPurchases() }
                            }
                            Divider().background(palettePTRValue.separatorPTR)
                            membershipRowPTR(titlePTRValue: "管理订阅", detailPTRValue: "在系统账户中查看或取消") {
                                if let urlPTRValue = URL(string: "https://apps.apple.com/account/subscriptions") {
                                    UIApplication.shared.open(urlPTRValue)
                                }
                            }
                        }
                    }

                    if let errorPTRMessage = subscriptionPTRValue.errorPTRMessage {
                        Text(verbatim: errorPTRMessage)
                            .font(.system(size: 12))
                            .foregroundStyle(palettePTRValue.errorPTR)
                    }
                    if let statusPTRMessage = subscriptionPTRValue.statusPTRMessage {
                        Text(verbatim: statusPTRMessage)
                            .font(.system(size: 12))
                            .foregroundStyle(palettePTRValue.successPTR)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }

    private var membershipBenefitsPTR: [(String, String)] {
        [
            ("infinity", "无限翻译与 AI 语境信息"),
            ("waveform", "语音对话、实时翻译无额度限制"),
            ("sparkles", "AI 写作工具与更多译文变体"),
            ("paintpalette", "全部主题与应用图标"),
            ("bolt.fill", "优先使用后续上线的新功能")
        ]
    }

    private func membershipRowPTR(
        titlePTRValue: String,
        detailPTRValue: String,
        actionPTRValue: @escaping () -> Void
    ) -> some View {
        Button(action: actionPTRValue) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: titlePTRValue)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                    Text(verbatim: detailPTRValue)
                        .font(.system(size: 12))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
            }
            .padding(.vertical, 10)
        }
        .buttonStyle(.plain)
    }
}

struct HomePTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @EnvironmentObject private var subscriptionPTRValue: SubscriptionPTRManager
    @Environment(\.ptrPalette) private var palettePTRValue

    private let columnsPTRValue = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "随身翻译器", subtitlePTRValue: "让沟通没有距离", showsPTRMenu: true) {
                HStack(spacing: 8) {
                    Button {
                        appModelPTRValue.presentPTRPaywall(.membershipPTR)
                    } label: {
                        Image(systemName: subscriptionPTRValue.isPTRPro ? "crown.fill" : "crown")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(palettePTRValue.actionPTR)
                            .frame(width: 36, height: 36)
                            .background(palettePTRValue.actionPTR.opacity(0.12))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("ptr.home.membership")
                    Button {
                        appModelPTRValue.navigatePTR(to: .settingsPTR)
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                            .frame(width: 36, height: 36)
                            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("ptr.home.settings")
                }
            }

            ScrollView {
                VStack(spacing: 18) {
                    languageHeroPTR
                    entryGridPTR
                    recentSectionPTR
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
                .padding(.top, 4)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }

    private var languageHeroPTR: some View {
        VStack(spacing: 16) {
            HStack {
                Text(verbatim: "翻译语言")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Text(verbatim: "点击语言可切换")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.6))
            }
            HStack(spacing: 10) {
                Button {
                    appModelPTRValue.pushPTR(.languagePTR(isSource: true))
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(verbatim: "源语言")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.white.opacity(0.65))
                        Text(verbatim: settingsPTRValue.sourcePTRLanguage.displayPTRName)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                Button {
                    withAnimation(.snappy) { settingsPTRValue.swapPTRLanguages() }
                } label: {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(.white.opacity(0.16))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("交换语言")
                Button {
                    appModelPTRValue.pushPTR(.languagePTR(isSource: false))
                } label: {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(verbatim: "目标语言")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.white.opacity(0.65))
                        Text(verbatim: settingsPTRValue.targetPTRLanguage.displayPTRName)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .buttonStyle(.plain)
            }
            Button {
                appModelPTRValue.navigatePTR(to: .translatePTR)
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "character.bubble.fill")
                    Text(verbatim: "开始翻译")
                        .font(.system(size: 16, weight: .semibold))
                    Spacer()
                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundStyle(palettePTRValue.actionPTR)
                .padding(.horizontal, 16)
                .frame(height: 50)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ptr.home.translate")
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [palettePTRValue.actionPTR, palettePTRValue.colorPTR(.actionIndigoPTR)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: palettePTRValue.actionPTR.opacity(0.25), radius: 16, y: 8)
    }

    private var entryGridPTR: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(verbatim: "全部功能")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(palettePTRValue.primaryTextPTR)
            LazyVGrid(columns: columnsPTRValue, spacing: 12) {
                homeEntryCardPTR(
                    iconPTRValue: "text.bubble",
                    titlePTRValue: "文本翻译",
                    detailPTRValue: "输入文字即刻翻译",
                    tintPTRValue: palettePTRValue.colorPTR(.actionBluePTR)
                ) {
                    appModelPTRValue.navigatePTR(to: .translatePTR)
                }
                homeEntryCardPTR(
                    iconPTRValue: "camera.viewfinder",
                    titlePTRValue: "相机翻译",
                    detailPTRValue: "拍摄或导入图片",
                    tintPTRValue: palettePTRValue.colorPTR(.actionGreenPTR)
                ) {
                    appModelPTRValue.navigatePTR(to: .cameraPTR)
                }
                homeEntryCardPTR(
                    iconPTRValue: "arkit",
                    titlePTRValue: "AR 实时翻译",
                    detailPTRValue: "对准画面即时识别",
                    tintPTRValue: palettePTRValue.colorPTR(.actionPurplePTR)
                ) {
                    appModelPTRValue.navigatePTR(to: .arPTR)
                }
                homeEntryCardPTR(
                    iconPTRValue: "waveform",
                    titlePTRValue: "语音翻译",
                    detailPTRValue: "说一句，立即翻译",
                    tintPTRValue: palettePTRValue.colorPTR(.actionOrangePTR)
                ) {
                    appModelPTRValue.navigatePTR(to: .translatePTR)
                    appModelPTRValue.startSpeakingPTRValue = true
                }
                homeEntryCardPTR(
                    iconPTRValue: "person.2.wave.2",
                    titlePTRValue: "对话翻译",
                    detailPTRValue: "面对面双向交流",
                    tintPTRValue: palettePTRValue.colorPTR(.actionIndigoPTR)
                ) {
                    appModelPTRValue.navigatePTR(to: .conversationPTR)
                }
                homeEntryCardPTR(
                    iconPTRValue: "sparkles",
                    titlePTRValue: "AI 助手",
                    detailPTRValue: "提问与智能改写",
                    tintPTRValue: palettePTRValue.colorPTR(.actionPurplePTR)
                ) {
                    appModelPTRValue.navigatePTR(to: .chatPTR)
                }
            }
        }
    }

    private func homeEntryCardPTR(
        iconPTRValue: String,
        titlePTRValue: String,
        detailPTRValue: String,
        tintPTRValue: Color,
        actionPTRValue: @escaping () -> Void
    ) -> some View {
        Button(action: actionPTRValue) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: iconPTRValue)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(tintPTRValue)
                    .frame(width: 42, height: 42)
                    .background(tintPTRValue.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Text(verbatim: detailPTRValue)
                    .font(.system(size: 11))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(palettePTRValue.pureBackgroundPTR)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("ptr.home.entry.\(titlePTRValue)")
    }

    @ViewBuilder
    private var recentSectionPTR: some View {
        if settingsPTRValue.isPTRShowRecentsEnabled && !recordsPTRValue.historyPTRRecords.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(verbatim: "最近翻译")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                    Spacer()
                    Button {
                        appModelPTRValue.navigatePTR(to: .historyPTR)
                    } label: {
                        Text(verbatim: "全部")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(palettePTRValue.actionPTR)
                    }
                    .buttonStyle(.plain)
                }
                VStack(spacing: 8) {
                    ForEach(recordsPTRValue.historyPTRRecords.prefix(3)) { recordPTRValue in
                        Button {
                            appModelPTRValue.pushPTR(.readingPTR(recordPTRValue.id))
                        } label: {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "clock.arrow.circlepath")
                                    .foregroundStyle(palettePTRValue.actionPTR)
                                    .frame(width: 26, height: 26)
                                    .background(palettePTRValue.actionPTR.opacity(0.1))
                                    .clipShape(Circle())
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(verbatim: recordPTRValue.recordPTRSourceText)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                                        .lineLimit(1)
                                    Text(verbatim: recordPTRValue.recordPTRTargetText)
                                        .font(.system(size: 13))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                        .lineLimit(1)
                                }
                                Spacer()
                                Text(verbatim: "\(LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRSourceLanguage)) → \(LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRTargetLanguage))")
                                    .font(.system(size: 10))
                                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                            }
                            .padding(12)
                            .background(palettePTRValue.pureBackgroundPTR)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
