// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI

struct SubscriptionPTRPlanPicker: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var subscriptionPTRValue: SubscriptionPTRManager
    @Environment(\.ptrPalette) private var palettePTRValue
    @State private var selectedPTRPlanID: String?

    private var selectedPTRPlan: SubscriptionPTRPlan? {
        if let selectedPTRPlanID,
           let planPTRValue = subscriptionPTRValue.plansPTRValue.first(where: { $0.id == selectedPTRPlanID }) {
            return planPTRValue
        }
        return subscriptionPTRValue.plansPTRValue.first(where: { !$0.trialPTRDescription.isEmpty })
            ?? subscriptionPTRValue.plansPTRValue.first
    }

    var body: some View {
        VStack(spacing: 14) {
            ForEach(subscriptionPTRValue.plansPTRValue) { planPTRValue in
                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        selectedPTRPlanID = planPTRValue.id
                    }
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 5) {
                            HStack(spacing: 6) {
                                Text(verbatim: planPTRValue.titlePTRValue)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                                if planPTRValue.isPTRFeatured {
                                    Text(verbatim: "推荐")
                                        .font(.system(size: 10, weight: .bold))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 3)
                                        .background(palettePTRValue.actionPTR)
                                        .clipShape(Capsule())
                                }
                            }
                            Text(verbatim: planPTRValue.subtitlePTRValue)
                                .font(.system(size: 12))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            if !planPTRValue.trialPTRDescription.isEmpty {
                                Text(verbatim: planPTRValue.trialPTRDescription)
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.successPTR)
                            }
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(verbatim: planPTRValue.displayPTRPrice)
                                .font(.system(size: 17, weight: .bold))
                                .foregroundStyle(palettePTRValue.primaryTextPTR)
                            Text(verbatim: planPTRValue.periodPTRValue)
                                .font(.system(size: 11))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        }
                        Image(systemName: selectedPTRPlan?.id == planPTRValue.id ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(
                                selectedPTRPlan?.id == planPTRValue.id
                                    ? palettePTRValue.actionPTR
                                    : palettePTRValue.colorPTR(.labelTertiaryPTR)
                            )
                    }
                    .padding(14)
                    .background(palettePTRValue.pureBackgroundPTR)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(
                                selectedPTRPlan?.id == planPTRValue.id
                                    ? palettePTRValue.actionPTR
                                    : palettePTRValue.separatorPTR.opacity(0.4),
                                lineWidth: selectedPTRPlan?.id == planPTRValue.id ? 2 : 0.5
                            )
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.paywall.plan.\(planPTRValue.id)")
            }

            if let errorPTRMessage = subscriptionPTRValue.errorPTRMessage {
                Text(verbatim: errorPTRMessage)
                    .font(.system(size: 12))
                    .foregroundStyle(palettePTRValue.errorPTR)
                    .multilineTextAlignment(.center)
            }
            if let statusPTRMessage = subscriptionPTRValue.statusPTRMessage {
                Text(verbatim: statusPTRMessage)
                    .font(.system(size: 12))
                    .foregroundStyle(palettePTRValue.successPTR)
                    .multilineTextAlignment(.center)
            }

            PTRPrimaryButton(
                titlePTRValue: subscriptionPTRValue.isPTRPro
                    ? "已开通会员"
                    : (selectedPTRPlan?.trialPTRDescription.isEmpty == false ? "开始免费试用" : "立即订阅"),
                isLoadingPTRValue: subscriptionPTRValue.isLoadingPTRValue,
                isEnabledPTRValue: !subscriptionPTRValue.isPTRPro && selectedPTRPlan != nil,
                actionPTRValue: {
                    guard let selectedPTRPlan else { return }
                    Task { await subscriptionPTRValue.purchasePTRPlan(selectedPTRPlan) }
                }
            )
            .accessibilityIdentifier("ptr.paywall.purchase")

            HStack(spacing: 18) {
                Button("恢复购买") {
                    Task { await subscriptionPTRValue.restorePTRPurchases() }
                }
                Button("隐私政策") {
                    if let urlPTRValue = URL(string: "https://einse.net/suishenfanyiqi/privacy.html") {
                        appModelPTRValue.safariPTRURL = urlPTRValue
                    }
                }
                Button("服务条款") {
                    if let urlPTRValue = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/") {
                        appModelPTRValue.safariPTRURL = urlPTRValue
                    }
                }
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            .padding(.top, 2)

            Text(verbatim: "订阅会自动续订，除非在当前周期结束前至少 24 小时取消。可在系统账户设置中管理或取消订阅。")
                .font(.system(size: 10))
                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
        .onAppear {
            if selectedPTRPlanID == nil {
                selectedPTRPlanID = selectedPTRPlan?.id
            }
        }
        .onChange(of: subscriptionPTRValue.plansPTRValue) { _ in
            if selectedPTRPlan == nil {
                selectedPTRPlanID = subscriptionPTRValue.plansPTRValue.first?.id
            }
        }
    }
}

struct PaywallPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var subscriptionPTRValue: SubscriptionPTRManager
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.dismiss) private var dismissPTRValue
    @Environment(\.ptrPalette) private var palettePTRValue

    let contextPTRValue: PaywallPTRContext
    var isPTREmbedded = false
    var onFinishPTRValue: (() -> Void)?

    private let benefitsPTRValue: [(String, String)] = [
        ("infinity", "不限次数翻译与 AI 语境信息"),
        ("waveform", "语音对话与实时翻译"),
        ("sparkles", "AI 写作工具与译文变体"),
        ("crown", "全部主题与专属应用图标")
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(ptrHexPTRValue: "#0B1628"), Color(ptrHexPTRValue: "#123A70")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    HStack {
                        if !isPTREmbedded {
                            Button {
                                dismissPTRValue()
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .frame(width: 36, height: 36)
                                    .background(.white.opacity(0.14))
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("ptr.paywall.close")
                            .accessibilityLabel("关闭订阅页")
                        }
                        Spacer()
                        Text(verbatim: "随身翻译器 会员")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white.opacity(0.8))
                        Spacer()
                        Color.clear.frame(width: 36, height: 36)
                    }
                    .padding(.top, 8)

                    VStack(spacing: 12) {
                        Image(systemName: contextPTRValue.reasonPTRValue == .keyboardPTR ? "keyboard.fill" : "crown.fill")
                            .font(.system(size: 40, weight: .semibold))
                            .foregroundStyle(.yellow)
                            .frame(width: 82, height: 82)
                            .background(.white.opacity(0.12))
                            .clipShape(Circle())
                        Text(verbatim: contextPTRValue.reasonPTRValue.headlinePTRValue)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                        Text(verbatim: contextPTRValue.reasonPTRValue.detailPTRValue)
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.78))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(benefitsPTRValue.enumerated()), id: \.offset) { _, benefitPTRValue in
                            HStack(spacing: 10) {
                                Image(systemName: benefitPTRValue.0)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.yellow)
                                    .frame(width: 26, height: 26)
                                    .background(.white.opacity(0.1))
                                    .clipShape(Circle())
                                Text(verbatim: benefitPTRValue.1)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(.white.opacity(0.9))
                                Spacer()
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 14)
                    .background(.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    SubscriptionPTRPlanPicker()

                    if isPTREmbedded {
                        Button {
                            finishPTROnboarding()
                        } label: {
                            Text(verbatim: "以后再说")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.white.opacity(0.8))
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("ptr.paywall.skip")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
        }
        .onChange(of: subscriptionPTRValue.isPTRPro) { newPTRValue in
            if newPTRValue {
                if isPTREmbedded {
                    finishPTROnboarding()
                } else {
                    dismissPTRValue()
                }
            }
        }
    }

    private func finishPTROnboarding() {
        if let onFinishPTRValue {
            onFinishPTRValue()
        } else {
            dismissPTRValue()
        }
    }
}
