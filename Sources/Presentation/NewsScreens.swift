// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI

struct NewsPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var newsPTRValue: NewsPTRStore
    @Environment(\.ptrPalette) private var palettePTRValue

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "新闻阅读", showsPTRMenu: true) {
                HStack(spacing: 8) {
                    Button {
                        appModelPTRValue.pushPTR(.newsSearchPTR)
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                            .frame(width: 36, height: 36)
                            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("搜索新闻")
                    Button {
                        appModelPTRValue.pushPTR(.newsChannelsPTR)
                    } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                            .frame(width: 36, height: 36)
                            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("管理频道")
                }
            }
            if !newsPTRValue.hasPTRSelectedChannels {
                ScrollView {
                    PTREmptyStateView(
                        systemPTRImage: "newspaper",
                        titlePTRValue: "选择频道开始阅读",
                        messagePTRValue: "从 34 个新闻频道中选择你感兴趣的内容。",
                        actionPTRTitle: "选择频道",
                        actionPTRValue: { appModelPTRValue.pushPTR(.newsChannelsPTR) }
                    )
                    .padding(.top, 40)
                }
            } else if newsPTRValue.isLoadingPTRValue && newsPTRValue.articlesPTRValue.isEmpty {
                Spacer()
                ProgressView("正在加载新闻…")
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                Spacer()
            } else if let errorPTRValue = newsPTRValue.errorPTRValue {
                ScrollView {
                    PTREmptyStateView(
                        systemPTRImage: "exclamationmark.triangle",
                        titlePTRValue: "加载失败",
                        messagePTRValue: errorPTRValue,
                        actionPTRTitle: "重试",
                        actionPTRValue: {
                            Task {
                                await newsPTRValue.loadPTRArticles(
                                    configurationPTRValue: settingsPTRValue.servicePTRConfiguration,
                                    languagePTRCode: settingsPTRValue.targetPTRLanguageCode
                                )
                            }
                        }
                    )
                    .padding(.top, 40)
                }
            } else if newsPTRValue.articlesPTRValue.isEmpty {
                ScrollView {
                    PTREmptyStateView(
                        systemPTRImage: "tray",
                        titlePTRValue: "暂时没有内容",
                        messagePTRValue: "当前频道没有可显示的新闻，换个频道试试。",
                        actionPTRTitle: "管理频道",
                        actionPTRValue: { appModelPTRValue.pushPTR(.newsChannelsPTR) }
                    )
                    .padding(.top, 40)
                }
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        if newsPTRValue.isPTRUsingSampleContent {
                            HStack(spacing: 6) {
                                Image(systemName: "info.circle")
                                Text(verbatim: "演示内容：配置新闻服务后将显示实时新闻。")
                                    .font(.system(size: 10, weight: .medium))
                            }
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                        ForEach(newsPTRValue.articlesPTRValue) { articlePTRValue in
                            Button {
                                appModelPTRValue.pushPTR(.newsArticlePTR(articlePTRValue.id))
                            } label: {
                                newsCardPTR(articlePTRValue)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("ptr.news.article.\(articlePTRValue.id)")
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
                .refreshable {
                    await newsPTRValue.loadPTRArticles(
                        configurationPTRValue: settingsPTRValue.servicePTRConfiguration,
                        languagePTRCode: settingsPTRValue.targetPTRLanguageCode
                    )
                }
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
        .task(id: newsPTRValue.selectedPTRChannelIDs) {
            guard newsPTRValue.hasPTRSelectedChannels else { return }
            await newsPTRValue.loadPTRArticles(
                configurationPTRValue: settingsPTRValue.servicePTRConfiguration,
                languagePTRCode: settingsPTRValue.targetPTRLanguageCode
            )
        }
    }

    private func newsCardPTR(_ articlePTRValue: NewsPTRArticle) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                LinearGradient(
                    colors: [
                        palettePTRValue.actionPTR.opacity(0.2),
                        palettePTRValue.colorPTR(.actionPurplePTR).opacity(0.15)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: articlePTRValue.symbolPTRName)
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(palettePTRValue.actionPTR)
            }
            .frame(width: 82, height: 82)
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
            VStack(alignment: .leading, spacing: 5) {
                Text(verbatim: articlePTRValue.titlePTRValue)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text(verbatim: articlePTRValue.summaryPTRValue)
                    .font(.system(size: 11))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                HStack(spacing: 6) {
                    Text(verbatim: articlePTRValue.sourcePTRValue)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(palettePTRValue.colorPTR(.actionPurplePTR))
                    Text(verbatim: "·")
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                    Text(verbatim: Self.dateFormatter.string(from: articlePTRValue.publishedPTRAt))
                        .font(.system(size: 10))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                    Spacer()
                }
            }
        }
        .padding(12)
        .background(palettePTRValue.pureBackgroundPTR)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private static let dateFormatter: DateFormatter = {
        let formatterPTRValue = DateFormatter()
        formatterPTRValue.locale = Locale(identifier: "zh_CN")
        formatterPTRValue.dateFormat = "MM月dd日"
        return formatterPTRValue
    }()
}

struct NewsChannelsPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var newsPTRValue: NewsPTRStore
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue
    @State private var selectionPTRValue = 0
    @State private var searchPTRText = ""

    private var filteredChannelsPTRValue: [NewsPTRChannel] {
        let trimmedPTRValue = searchPTRText.trimmingCharacters(in: .whitespacesAndNewlines)
        var basePTRValue = NewsPTRCatalog.channelsPTRValue
        if selectionPTRValue == 1 {
            basePTRValue = basePTRValue.filter { newsPTRValue.selectedPTRChannelIDs.contains($0.id) }
        }
        guard !trimmedPTRValue.isEmpty else { return basePTRValue }
        return basePTRValue.filter { $0.namePTRValue.localizedCaseInsensitiveContains(trimmedPTRValue) }
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "新闻频道", subtitlePTRValue: "已选 \(newsPTRValue.selectedPTRChannelIDs.count) 个", showsPTRBack: true) {
                Button {
                    dismissPTRValue()
                } label: {
                    Text(verbatim: "完成")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .padding(.horizontal, 12)
                        .frame(height: 32)
                        .background(palettePTRValue.actionPTR.opacity(0.12))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            VStack(spacing: 10) {
                PTRSegmentControl(
                    itemsPTRValue: ["全部", "已选"],
                    selectionPTRValue: $selectionPTRValue,
                    namespacePTRValue: newsSegmentNamespacePTR
                )
                PTRSearchBar(textPTRValue: $searchPTRText, placeholderPTRValue: "搜索频道")
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(filteredChannelsPTRValue) { channelPTRValue in
                        Button {
                            newsPTRValue.togglePTRChannel(channelPTRValue)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: newsPTRValue.selectedPTRChannelIDs.contains(channelPTRValue.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundStyle(newsPTRValue.selectedPTRChannelIDs.contains(channelPTRValue.id)
                                        ? palettePTRValue.actionPTR
                                        : palettePTRValue.colorPTR(.labelTertiaryPTR))
                                ZStack {
                                    Circle()
                                        .fill(palettePTRValue.actionPTR.opacity(0.12))
                                        .frame(width: 30, height: 30)
                                    Text(verbatim: String(channelPTRValue.namePTRValue.prefix(1)))
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(palettePTRValue.actionPTR)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(verbatim: channelPTRValue.namePTRValue)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                                    if channelPTRValue.isGoogleNewsPTRValue {
                                        Text(verbatim: "Google 新闻")
                                            .font(.system(size: 10))
                                            .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                                    }
                                }
                                Spacer()
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("ptr.news.channel.\(channelPTRValue.id)")
                        if channelPTRValue.id != filteredChannelsPTRValue.last?.id {
                            PTRSettingsDivider()
                        }
                    }
                    if filteredChannelsPTRValue.isEmpty {
                        PTREmptyStateView(
                            systemPTRImage: "checkmark.seal",
                            titlePTRValue: "还没有选择频道",
                            messagePTRValue: "切换到「全部」并选择你感兴趣的新闻来源。"
                        )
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

    @Namespace private var newsSegmentNamespacePTR
}

struct NewsSearchPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var newsPTRValue: NewsPTRStore
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue
    @State private var queryPTRText = ""

    private var resultsPTRValue: [NewsPTRArticle] {
        let trimmedPTRValue = queryPTRText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPTRValue.isEmpty else { return [] }
        let basePTRValue = newsPTRValue.articlesPTRValue.isEmpty
            ? NewsPTRCatalog.sampleArticlesPTRValue
            : newsPTRValue.articlesPTRValue
        return basePTRValue.filter {
            $0.titlePTRValue.localizedCaseInsensitiveContains(trimmedPTRValue)
                || $0.summaryPTRValue.localizedCaseInsensitiveContains(trimmedPTRValue)
                || $0.bodyPTRValue.localizedCaseInsensitiveContains(trimmedPTRValue)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "搜索新闻", showsPTRBack: true)
            PTRSearchBar(textPTRValue: $queryPTRText, placeholderPTRValue: "输入关键词")
                .padding(.horizontal, 16)
                .padding(.bottom, 10)
            if queryPTRText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                ScrollView {
                    PTREmptyStateView(
                        systemPTRImage: "magnifyingglass",
                        titlePTRValue: "搜索新闻",
                        messagePTRValue: "输入关键词，查找标题或正文中的内容。"
                    )
                    .padding(.top, 40)
                }
            } else if resultsPTRValue.isEmpty {
                ScrollView {
                    PTREmptyStateView(
                        systemPTRImage: "magnifyingglass",
                        titlePTRValue: "未找到结果",
                        messagePTRValue: "换个关键词试试。"
                    )
                    .padding(.top, 40)
                }
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(resultsPTRValue) { articlePTRValue in
                            Button {
                                appModelPTRValue.pushPTR(.newsArticlePTR(articlePTRValue.id))
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(verbatim: articlePTRValue.titlePTRValue)
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                                            .multilineTextAlignment(.leading)
                                        Text(verbatim: articlePTRValue.sourcePTRValue)
                                            .font(.system(size: 10))
                                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                                }
                                .padding(12)
                                .background(palettePTRValue.pureBackgroundPTR)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 24)
                }
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }
}

struct NewsArticlePTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var newsPTRValue: NewsPTRStore
    @Environment(\.ptrPalette) private var palettePTRValue
    @State private var showTranslationPTR = false

    let articlePTRIdentifier: String

    private var articlePTRValue: NewsPTRArticle? {
        newsPTRValue.articlesPTRValue.first(where: { $0.id == articlePTRIdentifier })
            ?? NewsPTRCatalog.sampleArticlesPTRValue.first(where: { $0.id == articlePTRIdentifier })
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: articlePTRValue?.sourcePTRValue ?? "文章", showsPTRBack: true) {
                Button {
                    appModelPTRValue.pushPTR(.languagePTR(isSource: false))
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "globe")
                        Text(verbatim: settingsPTRValue.targetPTRLanguage.displayPTRName)
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(palettePTRValue.actionPTR)
                    .padding(.horizontal, 10)
                    .frame(height: 32)
                    .background(palettePTRValue.actionPTR.opacity(0.1))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            if let articlePTRValue {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        ZStack {
                            LinearGradient(
                                colors: [
                                    palettePTRValue.actionPTR.opacity(0.22),
                                    palettePTRValue.colorPTR(.actionPurplePTR).opacity(0.18)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            Image(systemName: articlePTRValue.symbolPTRName)
                                .font(.system(size: 54, weight: .light))
                                .foregroundStyle(palettePTRValue.actionPTR.opacity(0.8))
                        }
                        .frame(height: 180)
                        .frame(maxWidth: .infinity)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        HStack(spacing: 8) {
                            Text(verbatim: Self.dateFormatter.string(from: articlePTRValue.publishedPTRAt))
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            Text(verbatim: "·")
                                .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                            Text(verbatim: articlePTRValue.sourcePTRValue)
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(palettePTRValue.actionPTR)
                            Spacer()
                            if articlePTRValue.translatedPTRAvailable {
                                PTRSegmentControl(
                                    itemsPTRValue: ["原文", "译文"],
                                    selectionPTRValue: Binding(
                                        get: { showTranslationPTR ? 1 : 0 },
                                        set: { showTranslationPTR = $0 == 1 }
                                    ),
                                    namespacePTRValue: articleSegmentNamespacePTR
                                )
                                .frame(width: 120)
                            }
                        }
                        Text(verbatim: showTranslationPTR && articlePTRValue.translatedPTRAvailable
                            ? articlePTRValue.translatedPTRTitle
                            : articlePTRValue.titlePTRValue)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(verbatim: showTranslationPTR && articlePTRValue.translatedPTRAvailable
                            ? articlePTRValue.translatedPTRBody
                            : articlePTRValue.bodyPTRValue)
                            .font(.system(size: 16))
                            .foregroundStyle(palettePTRValue.primaryTextPTR.opacity(0.92))
                            .lineSpacing(6)
                            .fixedSize(horizontal: false, vertical: true)
                            .textSelection(.enabled)
                        if !articlePTRValue.translatedPTRAvailable,
                           settingsPTRValue.targetPTRLanguageCode != "zh-Hans" {
                            HStack(spacing: 8) {
                                Image(systemName: "info.circle")
                                Text(verbatim: "该文章暂无\(settingsPTRValue.targetPTRLanguage.displayPTRName)译文。配置 AI 翻译服务后可自动翻译正文。")
                                    .font(.system(size: 11))
                            }
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        HStack(spacing: 12) {
                            Button {
                                appModelPTRValue.presentPTRShare([articlePTRValue.titlePTRValue + "\n" + articlePTRValue.bodyPTRValue])
                            } label: {
                                Label("分享", systemImage: "square.and.arrow.up")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(palettePTRValue.actionPTR)
                                    .padding(.horizontal, 12)
                                    .frame(height: 36)
                                    .background(palettePTRValue.actionPTR.opacity(0.1))
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                            if !articlePTRValue.urlPTRValue.isEmpty,
                               let urlPTRValue = URL(string: articlePTRValue.urlPTRValue) {
                                Button {
                                    appModelPTRValue.safariPTRURL = urlPTRValue
                                } label: {
                                    Label("打开原文", systemImage: "safari")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.bottom, 24)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                }
            } else {
                PTREmptyStateView(
                    systemPTRImage: "doc.questionmark",
                    titlePTRValue: "文章不存在",
                    messagePTRValue: "该文章可能已从列表中移除。"
                )
                Spacer()
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
    }

    @Namespace private var articleSegmentNamespacePTR

    private static let dateFormatter: DateFormatter = {
        let formatterPTRValue = DateFormatter()
        formatterPTRValue.locale = Locale(identifier: "zh_CN")
        formatterPTRValue.dateFormat = "yyyy年MM月dd日"
        return formatterPTRValue
    }()
}
