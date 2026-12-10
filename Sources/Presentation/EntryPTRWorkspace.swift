// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI

struct EntryPTRWorkspace: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @EnvironmentObject private var subscriptionPTRValue: SubscriptionPTRManager
    @Environment(\.ptrPalette) private var palettePTRValue

    var body: some View {
        Group {
            if appModelPTRValue.isPTRPad {
                HStack(spacing: 0) {
                    SidebarPTRView(isPTRCompact: false)
                        .frame(width: 292)
                    Rectangle()
                        .fill(palettePTRValue.separatorPTR.opacity(0.5))
                        .frame(width: 0.5)
                    navigationPTRStack
                }
            } else {
                ZStack(alignment: .leading) {
                    navigationPTRStack
                    if appModelPTRValue.isSidebarPTROpen {
                        Color.black.opacity(0.32)
                            .ignoresSafeArea()
                            .onTapGesture {
                                withAnimation(.snappy(duration: 0.24)) {
                                    appModelPTRValue.isSidebarPTROpen = false
                                }
                            }
                            .transition(.opacity)
                            .zIndex(10)
                        SidebarPTRView(isPTRCompact: true)
                            .frame(width: min(UIScreen.main.bounds.width * 0.82, 330))
                            .transition(.move(edge: .leading))
                            .zIndex(20)
                    }
                }
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .onChange(of: recordsPTRValue.noticePTRValue) { newPTRValue in
            if let newPTRValue {
                appModelPTRValue.showPTRBanner(newPTRValue, isErrorPTRValue: true)
                recordsPTRValue.noticePTRValue = nil
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .ptrInsertTranslationText)) { notificationPTRValue in
            if let textPTRValue = notificationPTRValue.userInfo?["text"] as? String {
                _ = textPTRValue
            }
        }
    }

    private var navigationPTRStack: some View {
        NavigationStack(path: $appModelPTRValue.pathPTRValue) {
            sectionRootPTRView(appModelPTRValue.sectionPTRValue)
                .navigationDestination(for: AppPTRRoute.self) { routePTRValue in
                    PTRRouteDestination(routePTRValue: routePTRValue)
                }
        }
        .toolbar(.hidden, for: .navigationBar)
        .toolbarBackground(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private func sectionRootPTRView(_ sectionPTRValue: AppPTRSection) -> some View {
        switch sectionPTRValue {
        case .homePTR:
            HomePTRScreen()
        case .translatePTR:
            TranslationPTRScreen()
        case .cameraPTR:
            CameraPTRScreen()
        case .arPTR:
            ARPTRScreen()
        case .conversationPTR:
            ConversationPTRScreen()
        case .chatPTR:
            ChatPTRScreen()
        case .historyPTR:
            HistoryPTRScreen(initialPTRTab: 0)
        case .favoritesPTR:
            HistoryPTRScreen(initialPTRTab: 1)
        case .newsPTR:
            NewsPTRScreen()
        case .membershipPTR:
            MembershipPTRScreen()
        case .settingsPTR:
            SettingsPTRScreen()
        }
    }
}

struct PTRRouteDestination: View {
    let routePTRValue: AppPTRRoute

    var body: some View {
        switch routePTRValue {
        case .languagePTR(let isPTRSource):
            LanguagePTRScreen(initialPTRIsSource: isPTRSource)
        case .expandedPTR(let identifierPTRValue):
            ExpandedPTRScreen(recordPTRIdentifier: identifierPTRValue)
        case .writingPTR:
            WritingToolsPTRScreen()
        case .voiceOptionsPTR:
            VoiceOptionsPTRScreen()
        case .readingPTR(let identifierPTRValue):
            ReadingModePTRScreen(recordPTRIdentifier: identifierPTRValue)
        case .newsChannelsPTR:
            NewsChannelsPTRScreen()
        case .newsArticlePTR(let identifierPTRValue):
            NewsArticlePTRScreen(articlePTRIdentifier: identifierPTRValue)
        case .newsSearchPTR:
            NewsSearchPTRScreen()
        case .settingsPagePTR(let pagePTRValue):
            SettingsDetailPTRScreen(pagePTRValue: pagePTRValue)
        case .faceTimeSessionPTR:
            FaceTimeSessionPTRScreen()
        }
    }
}

struct SidebarPTRView: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var subscriptionPTRValue: SubscriptionPTRManager
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.ptrPalette) private var palettePTRValue
    let isPTRCompact: Bool

    private var groupsPTRValue: [(String, [AppPTRSection])] {
        var resultPTRValue: [(String, [AppPTRSection])] = []
        let orderedPTRValue: [AppPTRSection] = [.homePTR, .translatePTR, .cameraPTR, .arPTR,
                                                .conversationPTR, .chatPTR,
                                                .historyPTR, .favoritesPTR, .newsPTR,
                                                .membershipPTR, .settingsPTR]
        for sectionPTRValue in orderedPTRValue {
            let groupPTRValue = sectionPTRValue.groupPTRTitle
            if let indexPTRValue = resultPTRValue.firstIndex(where: { $0.0 == groupPTRValue }) {
                resultPTRValue[indexPTRValue].1.append(sectionPTRValue)
            } else {
                resultPTRValue.append((groupPTRValue, [sectionPTRValue]))
            }
        }
        return resultPTRValue
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "character.bubble.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(palettePTRValue.actionPTR)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: "随身翻译器")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                    Text(verbatim: subscriptionPTRValue.isPTRPro ? "会员已开通" : "免费版")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                }
                Spacer()
                if isPTRCompact {
                    Button {
                        withAnimation(.snappy(duration: 0.24)) {
                            appModelPTRValue.isSidebarPTROpen = false
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                            .frame(width: 32, height: 32)
                            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("ptr.sidebar.close")
                    .accessibilityLabel("关闭菜单")
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 18)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(groupsPTRValue, id: \.0) { groupPTRValue in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(verbatim: groupPTRValue.0)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                                .padding(.horizontal, 18)
                            ForEach(groupPTRValue.1) { sectionPTRValue in
                                Button {
                                    appModelPTRValue.navigatePTR(to: sectionPTRValue)
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: sectionPTRValue.iconPTRName)
                                            .font(.system(size: 16, weight: .semibold))
                                            .frame(width: 22)
                                        Text(verbatim: sectionPTRValue.titlePTRValue)
                                            .font(.system(size: 15, weight: .medium))
                                        Spacer()
                                        if sectionPTRValue == .membershipPTR && subscriptionPTRValue.isPTRPro {
                                            Text(verbatim: "已开通")
                                                .font(.system(size: 10, weight: .semibold))
                                                .foregroundStyle(palettePTRValue.actionPTR)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 3)
                                                .background(palettePTRValue.actionPTR.opacity(0.12))
                                                .clipShape(Capsule())
                                        }
                                    }
                                    .foregroundStyle(
                                        appModelPTRValue.sectionPTRValue == sectionPTRValue
                                            ? palettePTRValue.actionPTR
                                            : palettePTRValue.primaryTextPTR
                                    )
                                    .padding(.horizontal, 12)
                                    .frame(height: 44)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                            .fill(
                                                appModelPTRValue.sectionPTRValue == sectionPTRValue
                                                    ? palettePTRValue.actionPTR.opacity(0.12)
                                                    : Color.clear
                                            )
                                    )
                                    .padding(.horizontal, 6)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("ptr.sidebar.item.\(sectionPTRValue.rawValue)")
                            }
                        }
                    }
                }
                .padding(.bottom, 16)
            }

            VStack(spacing: 8) {
                if !subscriptionPTRValue.isPTRPro {
                    Button {
                        appModelPTRValue.presentPTRPaywall(.membershipPTR)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "crown.fill")
                                .foregroundStyle(.white)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(verbatim: "升级会员")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text(verbatim: "解锁全部高级功能")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.white.opacity(0.85))
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 54)
                        .background(
                            LinearGradient(
                                colors: [palettePTRValue.actionPTR, palettePTRValue.colorPTR(.actionIndigoPTR)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 12)
                }
                Text(verbatim: "版本 \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")
                    .font(.system(size: 10))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                    .padding(.bottom, 10)
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(palettePTRValue.pureBackgroundPTR.ignoresSafeArea())
    }
}
