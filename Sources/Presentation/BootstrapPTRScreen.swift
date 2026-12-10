// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI

/// 组合根：创建应用模型、装配数据存储与页面工作区。
struct BootstrapPTRScreen: View {
    @StateObject private var appModelPTRValue = AppPTRModel()

    var body: some View {
        RootPTRAppView()
            .environmentObject(appModelPTRValue)
            .environmentObject(appModelPTRValue.settingsPTRValue)
            .environmentObject(appModelPTRValue.subscriptionPTRValue)
            .environmentObject(appModelPTRValue.networkPTRValue)
            .environmentObject(appModelPTRValue.newsPTRValue)
            .environmentObject(appModelPTRValue.speechPTRValue)
    }
}

struct RootPTRAppView: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.colorScheme) private var colorSchemePTRValue

    private var palettePTRValue: ThemePTRPalette {
        ThemePTRPalette(
            themePTRIdentifier: settingsPTRValue.themePTRIdentifier,
            appearancePTRDark: colorSchemePTRValue == .dark
        )
    }

    var body: some View {
        Group {
            switch appModelPTRValue.bootPTRState {
            case .loadingPTR:
                bootstrapLoadingPTRView
            case .failedPTR(let messagePTRValue):
                bootstrapFailedPTRView(messagePTRValue)
            case .readyPTR:
                if !settingsPTRValue.hasPTRCompletedOnboarding {
                    OnboardingPTRFlow()
                } else if let storePTRValue = appModelPTRValue.recordsPTRValue {
                    EntryPTRWorkspace()
                        .environmentObject(storePTRValue)
                } else {
                    bootstrapLoadingPTRView
                }
            }
        }
        .environment(\.ptrPalette, palettePTRValue)
        .preferredColorScheme(
            settingsPTRValue.appearancePTRMode == .lightPTR
                ? .light
                : settingsPTRValue.appearancePTRMode == .darkPTR ? .dark : nil
        )
        .task {
            await appModelPTRValue.bootPTRApp()
        }
        .onOpenURL { urlPTRValue in
            appModelPTRValue.handlePTRURL(urlPTRValue)
        }
        .onReceive(NotificationCenter.default.publisher(for: .ptrOpenRoute)) { notificationPTRValue in
            if let sectionRawPTRValue = notificationPTRValue.userInfo?["section"] as? String,
               let sectionPTRValue = AppPTRSection(rawValue: sectionRawPTRValue) {
                appModelPTRValue.navigatePTR(to: sectionPTRValue)
            }
            if let speakingPTRValue = notificationPTRValue.userInfo?["speaking"] as? Bool,
               speakingPTRValue {
                appModelPTRValue.navigatePTR(to: .translatePTR)
                appModelPTRValue.startSpeakingPTRValue = true
            }
        }
        .fullScreenCover(item: $appModelPTRValue.paywallPTRContext) { contextPTRValue in
            PaywallPTRScreen(contextPTRValue: contextPTRValue)
                .environmentObject(appModelPTRValue)
                .environmentObject(settingsPTRValue)
                .environmentObject(appModelPTRValue.subscriptionPTRValue)
                .environment(\.ptrPalette, palettePTRValue)
        }
        .sheet(item: $appModelPTRValue.sharePTRItem) { itemPTRValue in
            PTRShareSheet(itemsPTRValue: itemPTRValue.itemsPTRValue)
        }
        .sheet(isPresented: Binding(
            get: { appModelPTRValue.safariPTRURL != nil },
            set: { presentedPTRValue in
                if !presentedPTRValue { appModelPTRValue.safariPTRURL = nil }
            }
        )) {
            if let urlPTRValue = appModelPTRValue.safariPTRURL {
                PTRSafariView(urlPTRValue: urlPTRValue)
                    .ignoresSafeArea()
            }
        }
        .sheet(isPresented: $appModelPTRValue.isModelSheetPTRPresented) {
            ModelSelectionPTRScreen()
                .environmentObject(appModelPTRValue)
                .environmentObject(settingsPTRValue)
                .environmentObject(appModelPTRValue.subscriptionPTRValue)
                .environment(\.ptrPalette, palettePTRValue)
        }
        .overlay(alignment: .top) {
            if let bannerPTRValue = appModelPTRValue.bannerPTRValue {
                PTRBannerView(bannerPTRValue: bannerPTRValue)
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onTapGesture {
                        withAnimation(.easeOut(duration: 0.2)) {
                            appModelPTRValue.bannerPTRValue = nil
                        }
                    }
                    .zIndex(50)
            }
        }
        .tint(palettePTRValue.actionPTR)
    }

    private var bootstrapLoadingPTRView: some View {
        ZStack {
            palettePTRValue.backgroundGradientPTR.ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "character.bubble.fill")
                    .font(.system(size: 54, weight: .semibold))
                    .foregroundStyle(palettePTRValue.actionPTR)
                Text(verbatim: "随身翻译器")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                ProgressView("正在准备")
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            }
        }
    }

    private func bootstrapFailedPTRView(_ messagePTRValue: String) -> some View {
        ZStack {
            palettePTRValue.backgroundGradientPTR.ignoresSafeArea()
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(palettePTRValue.warningPTR)
                Text(verbatim: "无法启动随身翻译器")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Text(verbatim: messagePTRValue)
                    .font(.system(size: 14))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
        }
    }
}
