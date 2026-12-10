// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI

struct LanguagePTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue
    @State private var editingPTRIsSource: Bool
    @State private var searchPTRText = ""
    @State private var downloadingPTRCodes: Set<String> = []

    init(initialPTRIsSource: Bool) {
        _editingPTRIsSource = State(initialValue: initialPTRIsSource)
    }

    private var choicesPTRValue: [LanguagePTRValue] {
        let basePTRValue = editingPTRIsSource
            ? LanguagePTRCatalog.sourcePTRChoices
            : LanguagePTRCatalog.targetPTRChoices
        let trimmedPTRValue = searchPTRText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPTRValue.isEmpty else { return basePTRValue }
        return basePTRValue.filter {
            $0.namePTRChinese.localizedCaseInsensitiveContains(trimmedPTRValue)
                || $0.namePTREnglish.localizedCaseInsensitiveContains(trimmedPTRValue)
                || $0.codePTRValue.localizedCaseInsensitiveContains(trimmedPTRValue)
        }
    }

    private var selectedPTRCode: String {
        editingPTRIsSource ? settingsPTRValue.sourcePTRLanguageCode : settingsPTRValue.targetPTRLanguageCode
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "翻译语言", showsPTRBack: true) {
                Button {
                    withAnimation(.snappy) {
                        settingsPTRValue.swapPTRLanguages()
                    }
                } label: {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .frame(width: 36, height: 36)
                        .background(palettePTRValue.actionPTR.opacity(0.12))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("交换源语言和目标语言")
            }

            VStack(spacing: 12) {
                HStack(spacing: 10) {
                    languagePairButtonPTR(isSourcePTRValue: true)
                    Image(systemName: "arrow.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                    languagePairButtonPTR(isSourcePTRValue: false)
                }
                PTRSegmentControl(
                    itemsPTRValue: ["源语言", "目标语言"],
                    selectionPTRValue: Binding(
                        get: { editingPTRIsSource ? 0 : 1 },
                        set: { editingPTRIsSource = $0 == 0 }
                    ),
                    namespacePTRValue: languageSegmentNamespacePTR
                )
                PTRSearchBar(textPTRValue: $searchPTRText, placeholderPTRValue: "搜索语言")
                HStack(spacing: 11) {
                    Image(systemName: "waveform")
                        .foregroundStyle(palettePTRValue.colorPTR(.actionPurplePTR))
                        .frame(width: 30, height: 30)
                        .background(palettePTRValue.colorPTR(.actionPurplePTR).opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: "AI 语音")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                        Text(verbatim: "启用 AI 音色后无法调整语音与语速")
                            .font(.system(size: 10))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                    }
                    Spacer()
                    Toggle("", isOn: $settingsPTRValue.isPTRAIVoicesEnabled)
                        .labelsHidden()
                        .tint(palettePTRValue.actionPTR)
                        .scaleEffect(0.85)
                }
                .padding(.horizontal, 4)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(choicesPTRValue) { languagePTRValue in
                        languageRowPTR(languagePTRValue)
                        if languagePTRValue.id != choicesPTRValue.last?.id {
                            Divider()
                                .background(palettePTRValue.separatorPTR.opacity(0.4))
                                .padding(.leading, 52)
                        }
                    }
                    if choicesPTRValue.isEmpty {
                        PTREmptyStateView(
                            systemPTRImage: "magnifyingglass",
                            titlePTRValue: "没有找到该语言",
                            messagePTRValue: "试试输入语言的中文名或英文名。"
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
        .onAppear {
            editingPTRIsSource = editingPTRIsSource
        }
    }

    @Namespace private var languageSegmentNamespacePTR

    private func languagePairButtonPTR(isSourcePTRValue: Bool) -> some View {
        let isSelectedPTRValue = editingPTRIsSource == isSourcePTRValue
        let codePTRValue = isSourcePTRValue
            ? settingsPTRValue.sourcePTRLanguageCode
            : settingsPTRValue.targetPTRLanguageCode
        return Button {
            editingPTRIsSource = isSourcePTRValue
        } label: {
            VStack(alignment: .leading, spacing: 3) {
                Text(verbatim: isSourcePTRValue ? "源语言" : "目标语言")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                Text(verbatim: LanguagePTRCatalog.displayPTRName(forPTRCode: codePTRValue))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                isSelectedPTRValue
                    ? palettePTRValue.actionPTR.opacity(0.1)
                    : palettePTRValue.pureBackgroundPTR
            )
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        isSelectedPTRValue
                            ? palettePTRValue.actionPTR
                            : palettePTRValue.separatorPTR.opacity(0.4),
                        lineWidth: isSelectedPTRValue ? 1.5 : 0.5
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func languageRowPTR(_ languagePTRValue: LanguagePTRValue) -> some View {
        let isSelectedPTRValue = selectedPTRCode == languagePTRValue.codePTRValue
        let isDownloadedPTRValue = settingsPTRValue.downloadedPTRLanguageCodes.contains(languagePTRValue.codePTRValue)
        let isDownloadingPTRValue = downloadingPTRCodes.contains(languagePTRValue.codePTRValue)
        return Button {
            if editingPTRIsSource {
                settingsPTRValue.setPTRSourceLanguage(languagePTRValue)
            } else {
                settingsPTRValue.setPTRTargetLanguage(languagePTRValue)
            }
            dismissPTRValue()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: languagePTRValue.isPTRAutomatic ? "wand.and.stars" : "character.bubble")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(isSelectedPTRValue ? palettePTRValue.actionPTR : palettePTRValue.colorPTR(.labelSecondaryPTR))
                    .frame(width: 30, height: 30)
                    .background(
                        isSelectedPTRValue
                            ? palettePTRValue.actionPTR.opacity(0.12)
                            : palettePTRValue.colorPTR(.quaternaryFillPTR)
                    )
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
                if languagePTRValue.isPTRAutomatic {
                    Text(verbatim: "推荐")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(palettePTRValue.actionPTR)
                        .clipShape(Capsule())
                } else if languagePTRValue.supportsPTROffline {
                    if isDownloadingPTRValue {
                        ProgressView().controlSize(.mini)
                    } else if isDownloadedPTRValue {
                        Button {
                            settingsPTRValue.downloadedPTRLanguageCodes.removeAll { $0 == languagePTRValue.codePTRValue }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                Text(verbatim: "离线")
                                    .font(.system(size: 10, weight: .medium))
                            }
                            .foregroundStyle(palettePTRValue.successPTR)
                        }
                        .buttonStyle(.plain)
                    } else {
                        Button {
                            downloadPTRLanguage(languagePTRValue)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "arrow.down.circle")
                                Text(verbatim: "下载")
                                    .font(.system(size: 10, weight: .medium))
                            }
                            .foregroundStyle(palettePTRValue.actionPTR)
                        }
                        .buttonStyle(.plain)
                    }
                }
                if isSelectedPTRValue {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                }
            }
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("ptr.language.\(languagePTRValue.codePTRValue)")
    }

    private func downloadPTRLanguage(_ languagePTRValue: LanguagePTRValue) {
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

struct ModelSelectionPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var subscriptionPTRValue: SubscriptionPTRManager
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue

    private struct ModelPTRValue: Identifiable {
        let id: String
        let titlePTRValue: String
        let detailPTRValue: String
        let iconPTRValue: String
        let isPremiumPTRValue: Bool
    }

    private let modelsPTRValue: [ModelPTRValue] = [
        ModelPTRValue(id: "标准翻译", titlePTRValue: "标准翻译", detailPTRValue: "优先使用端上词典，必要时回退云端", iconPTRValue: "cpu", isPremiumPTRValue: false),
        ModelPTRValue(id: "离线词典", titlePTRValue: "离线词典", detailPTRValue: "仅使用内置离线词典，无需网络", iconPTRValue: "arrow.down.circle", isPremiumPTRValue: false),
        ModelPTRValue(id: "云端增强", titlePTRValue: "云端增强", detailPTRValue: "使用已配置的云端翻译服务，会员专享", iconPTRValue: "cloud", isPremiumPTRValue: true)
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: "翻译模型")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                    Text(verbatim: "选择最适合当前场景的翻译方式")
                        .font(.system(size: 12))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                }
                Spacer()
                Button {
                    dismissPTRValue()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                        .frame(width: 32, height: 32)
                        .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(18)
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(modelsPTRValue) { modelPTRValue in
                        Button {
                            if modelPTRValue.isPremiumPTRValue && !subscriptionPTRValue.isPTRPro {
                                dismissPTRValue()
                                Task { @MainActor in
                                    try? await Task.sleep(nanoseconds: 350_000_000)
                                    appModelPTRValue.presentPTRPaywall(.featurePTR)
                                }
                                return
                            }
                            settingsPTRValue.translationPTRModel = modelPTRValue.id
                            dismissPTRValue()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: modelPTRValue.iconPTRValue)
                                    .font(.system(size: 17, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.actionPTR)
                                    .frame(width: 40, height: 40)
                                    .background(palettePTRValue.actionPTR.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 5) {
                                        Text(verbatim: modelPTRValue.titlePTRValue)
                                            .font(.system(size: 15, weight: .semibold))
                                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                                        if modelPTRValue.isPremiumPTRValue {
                                            Text(verbatim: "会员")
                                                .font(.system(size: 9, weight: .bold))
                                                .foregroundStyle(.white)
                                                .padding(.horizontal, 5)
                                                .padding(.vertical, 2)
                                                .background(palettePTRValue.colorPTR(.actionOrangePTR))
                                                .clipShape(Capsule())
                                        }
                                    }
                                    Text(verbatim: modelPTRValue.detailPTRValue)
                                        .font(.system(size: 11))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                }
                                Spacer()
                                Image(systemName: settingsPTRValue.translationPTRModel == modelPTRValue.id ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 19, weight: .semibold))
                                    .foregroundStyle(
                                        settingsPTRValue.translationPTRModel == modelPTRValue.id
                                            ? palettePTRValue.actionPTR
                                            : palettePTRValue.colorPTR(.labelTertiaryPTR)
                                    )
                            }
                            .padding(12)
                            .background(palettePTRValue.pureBackgroundPTR)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                    Text(verbatim: "云端模型需要先在「设置 → 服务与密钥」中配置服务凭据。")
                        .font(.system(size: 10))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        .multilineTextAlignment(.center)
                        .padding(.top, 6)
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

struct ExpandedPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue
    let recordPTRIdentifier: UUID

    private var recordPTRValue: RecordsPTRRecord? {
        recordsPTRValue.recordPTR(forPTRIdentifier: recordPTRIdentifier)
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.black.opacity(0.95), Color(ptrHexPTRValue: "#10243D")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text(verbatim: "译文")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.65))
                    Spacer()
                    Button {
                        dismissPTRValue()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 38, height: 38)
                            .background(.white.opacity(0.16))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("关闭")
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        if let recordPTRValue {
                            Text(verbatim: "\(LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRSourceLanguage)) → \(LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRTargetLanguage))")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white.opacity(0.6))
                            Text(verbatim: recordPTRValue.recordPTRSourceText)
                                .font(.system(size: 17, weight: .medium))
                                .foregroundStyle(.white.opacity(0.6))
                            Text(verbatim: recordPTRValue.recordPTRTargetText)
                                .font(.system(size: 30, weight: .semibold))
                                .foregroundStyle(.white)
                                .textSelection(.enabled)
                            if !recordPTRValue.recordPTRTransliteration.isEmpty {
                                Text(verbatim: recordPTRValue.recordPTRTransliteration)
                                    .font(.system(size: 15))
                                    .italic()
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                            HStack(spacing: 14) {
                                Button {
                                    UIPasteboard.general.string = recordPTRValue.recordPTRTargetText
                                    appModelPTRValue.showPTRBanner("译文已复制")
                                } label: {
                                    expandedActionPTR(iconPTRValue: "doc.on.doc", titlePTRValue: "复制")
                                }
                                .buttonStyle(.plain)
                                Button {
                                    appModelPTRValue.presentPTRShare([
                                        "\(recordPTRValue.recordPTRSourceText)\n\n\(recordPTRValue.recordPTRTargetText)"
                                    ])
                                } label: {
                                    expandedActionPTR(iconPTRValue: "square.and.arrow.up", titlePTRValue: "分享")
                                }
                                .buttonStyle(.plain)
                                Button {
                                    if let urlPTRValue = PDFPTRExporter.makePTRPDF(
                                        groupsPTRValue: PDFPTRExporter.groupPTRRecords([recordPTRValue])
                                    ) {
                                        appModelPTRValue.presentPTRShare([urlPTRValue])
                                    }
                                } label: {
                                    expandedActionPTR(iconPTRValue: "doc.richtext", titlePTRValue: "导出 PDF")
                                }
                                .buttonStyle(.plain)
                            }
                        } else {
                            Text(verbatim: "记录已不存在")
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(20)
                }
            }
        }
        .ptrHideSystemNavigation()
        .toolbar(.hidden, for: .navigationBar)
    }

    private func expandedActionPTR(iconPTRValue: String, titlePTRValue: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: iconPTRValue)
            Text(verbatim: titlePTRValue)
        }
        .font(.system(size: 13, weight: .medium))
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .frame(height: 38)
        .background(.white.opacity(0.14))
        .clipShape(Capsule())
    }
}

struct WritingToolsPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue

    @State private var inputPTRValue = ""
    @State private var isPTRGenerating = false
    @State private var resultsPTRValue: [String] = []
    @State private var resultPTRIndex = -1
    @State private var selectedPTROptions: Set<AIWritingPTROption.KindPTR> = []
    @State private var regeneratePTRCount = 0
    @State private var errorPTRMessage: String?
    @State private var hasPTRSeeded = false

    private var currentPTRResult: String? {
        guard resultsPTRValue.indices.contains(resultPTRIndex) else { return nil }
        return resultsPTRValue[resultPTRIndex]
    }

    private var toneOptionsPTRValue: [AIWritingPTROption] {
        AIWritingPTROption.allPTRValue.filter { [.friendlyPTR, .professionalPTR, .funnyPTR, .flirtyPTR, .simplifiedPTR].contains($0.kindPTRValue) }
    }

    private var lengthOptionsPTRValue: [AIWritingPTROption] {
        AIWritingPTROption.allPTRValue.filter { [.concisePTR, .extendedPTR].contains($0.kindPTRValue) }
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "AI 写作工具", showsPTRBack: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    PTRCard {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(verbatim: "原文")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            TextEditor(text: $inputPTRValue)
                                .font(.system(size: 16))
                                .foregroundStyle(palettePTRValue.primaryTextPTR)
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 110)
                                .accessibilityIdentifier("ptr.writing.input")
                        }
                    }
                    PTRCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(verbatim: "语气")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            chipGridPTR(toneOptionsPTRValue)
                            Text(verbatim: "长度")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            chipGridPTR(lengthOptionsPTRValue)
                            Toggle(isOn: Binding(
                                get: { selectedPTROptions.contains(.fixGrammarPTR) },
                                set: { newPTRValue in
                                    if newPTRValue {
                                        selectedPTROptions.insert(.fixGrammarPTR)
                                    } else {
                                        selectedPTROptions.remove(.fixGrammarPTR)
                                    }
                                }
                            )) {
                                Text(verbatim: "修正拼写与语法")
                                    .font(.system(size: 14))
                                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                            }
                            .tint(palettePTRValue.actionPTR)
                        }
                    }
                    if let errorPTRMessage {
                        Text(verbatim: errorPTRMessage)
                            .font(.system(size: 12))
                            .foregroundStyle(palettePTRValue.errorPTR)
                            .padding(.horizontal, 4)
                    }
                    PTRPrimaryButton(
                        titlePTRValue: isPTRGenerating ? "生成中…" : "生成改写",
                        systemPTRImage: "wand.and.stars",
                        isLoadingPTRValue: isPTRGenerating,
                        isEnabledPTRValue: !inputPTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                        actionPTRValue: { generatePTR() }
                    )
                    .accessibilityIdentifier("ptr.writing.generate")

                    if let currentPTRResult {
                        PTRCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text(verbatim: "改写结果")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundStyle(palettePTRValue.colorPTR(.actionPurplePTR))
                                    Spacer()
                                    Text(verbatim: "本地智能")
                                        .font(.system(size: 9, weight: .medium))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                                }
                                Text(verbatim: currentPTRResult)
                                    .font(.system(size: 16))
                                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                                    .textSelection(.enabled)
                                HStack(spacing: 10) {
                                    writingActionPTR("复制") {
                                        UIPasteboard.general.string = currentPTRResult
                                        appModelPTRValue.showPTRBanner("已复制改写结果")
                                    }
                                    writingActionPTR("撤销") {
                                        if resultPTRIndex > 0 { resultPTRIndex -= 1 }
                                    }
                                    writingActionPTR("重做") {
                                        if resultPTRIndex < resultsPTRValue.count - 1 { resultPTRIndex += 1 }
                                    }
                                    writingActionPTR("再生成") {
                                        regeneratePTRCount += 1
                                        generatePTR(forceRegenerate: true)
                                    }
                                }
                                HStack(spacing: 10) {
                                    writingActionPTR("重试") {
                                        generatePTR()
                                    }
                                    writingActionPTR("写回原文") {
                                        NotificationCenter.default.post(
                                            name: .ptrInsertTranslationText,
                                            object: nil,
                                            userInfo: ["text": currentPTRResult]
                                        )
                                        dismissPTRValue()
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 24)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
        .onAppear {
            guard !hasPTRSeeded else { return }
            hasPTRSeeded = true
            if inputPTRValue.isEmpty {
                inputPTRValue = appModelPTRValue.writingPTRSeedText
            }
        }
    }

    private func chipGridPTR(_ optionsPTRValue: [AIWritingPTROption]) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 8)], spacing: 8) {
            ForEach(optionsPTRValue) { optionPTRValue in
                let isSelectedPTRValue = selectedPTROptions.contains(optionPTRValue.kindPTRValue)
                Button {
                    togglePTROption(optionPTRValue.kindPTRValue)
                } label: {
                    Text(verbatim: optionPTRValue.displayPTRName)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(isSelectedPTRValue ? .white : palettePTRValue.primaryTextPTR)
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .background(isSelectedPTRValue ? palettePTRValue.actionPTR : palettePTRValue.colorPTR(.quaternaryFillPTR))
                        .clipShape(Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func togglePTROption(_ optionPTRValue: AIWritingPTROption.KindPTR) {
        let toneKindsPTRValue: Set<AIWritingPTROption.KindPTR> = [.friendlyPTR, .professionalPTR, .funnyPTR, .flirtyPTR, .simplifiedPTR]
        let lengthKindsPTRValue: Set<AIWritingPTROption.KindPTR> = [.concisePTR, .extendedPTR]
        if selectedPTROptions.contains(optionPTRValue) {
            selectedPTROptions.remove(optionPTRValue)
            return
        }
        if toneKindsPTRValue.contains(optionPTRValue) {
            selectedPTROptions.subtract(toneKindsPTRValue)
        }
        if lengthKindsPTRValue.contains(optionPTRValue) {
            selectedPTROptions.subtract(lengthKindsPTRValue)
        }
        selectedPTROptions.insert(optionPTRValue)
    }

    private func generatePTR(forceRegenerate: Bool = false) {
        guard !isPTRGenerating else { return }
        let trimmedPTRValue = inputPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard AIPTRService.wordCount(trimmedPTRValue) >= 2 else {
            errorPTRMessage = "请至少输入两个词后再使用写作工具。"
            appModelPTRValue.showPTRBanner("请至少输入两个词", isErrorPTRValue: true)
            return
        }
        guard appModelPTRValue.consumePTRFeatureQuota(.writingPTR, paywallReasonPTRValue: .writingQuotaPTR) else {
            return
        }
        isPTRGenerating = true
        errorPTRMessage = nil
        let requestPTRValue = WritingPTRRequest(
            inputPTRValue: trimmedPTRValue,
            sourcePTRLanguageCode: settingsPTRValue.sourcePTRLanguageCode,
            targetPTRLanguageCode: settingsPTRValue.targetPTRLanguageCode,
            selectedPTROptions: AIWritingPTROption.allPTRValue.filter { selectedPTROptions.contains($0.kindPTRValue) },
            actionPTRValue: forceRegenerate ? .regeneratePTR : .rewritePTR,
            regeneratePTRCount: regeneratePTRCount
        )
        Task {
            defer { isPTRGenerating = false }
            do {
                let resultPTRValue = try await appModelPTRValue.aiPTRValue.rewritePTRText(
                    requestPTRValue,
                    configurationPTRValue: settingsPTRValue.servicePTRConfiguration
                )
                if resultPTRIndex < resultsPTRValue.count - 1 {
                    resultsPTRValue.removeSubrange((resultPTRIndex + 1)...)
                }
                resultsPTRValue.append(resultPTRValue.textPTRValue)
                resultPTRIndex = resultsPTRValue.count - 1
            } catch {
                errorPTRMessage = error.localizedDescription
            }
        }
    }

    private func writingActionPTR(_ titlePTRValue: String, actionPTRValue: @escaping () -> Void) -> some View {
        Button(action: actionPTRValue) {
            Text(verbatim: titlePTRValue)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(palettePTRValue.actionPTR)
                .padding(.horizontal, 10)
                .frame(height: 30)
                .background(palettePTRValue.actionPTR.opacity(0.1))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct VoiceOptionsPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.ptrPalette) private var palettePTRValue
    @State private var speedPTRValue: Double = 50

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "语音设置", showsPTRBack: true)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    PTRCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle(isOn: $settingsPTRValue.isPTRAIVoicesEnabled) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(verbatim: "AI 语音")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                                    Text(verbatim: "使用更自然的 AI 音色（需配置云端服务）")
                                        .font(.system(size: 11))
                                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                                }
                            }
                            .tint(palettePTRValue.actionPTR)
                        }
                    }
                    PTRCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(verbatim: "语速")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                                Spacer()
                                Text(verbatim: "\(Int(speedPTRValue))")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(palettePTRValue.actionPTR)
                            }
                            Slider(value: $speedPTRValue, in: 0...100, step: 1)
                                .tint(palettePTRValue.actionPTR)
                                .disabled(settingsPTRValue.isPTRAIVoicesEnabled)
                                .onChange(of: speedPTRValue) { newPTRValue in
                                    settingsPTRValue.aiPTRVoiceSpeed = newPTRValue
                                }
                            if settingsPTRValue.isPTRAIVoicesEnabled {
                                Text(verbatim: "启用 AI 语音后，语音与语速自定义不可用。")
                                    .font(.system(size: 11))
                                    .foregroundStyle(palettePTRValue.warningPTR)
                            }
                        }
                    }
                    Text(verbatim: "当前构建使用系统语音合成。配置 AI 语音服务后可在设置中启用更自然的音色。")
                        .font(.system(size: 11))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        .padding(.horizontal, 4)
                }
                .padding(.horizontal, 16)
                .padding(.top, 6)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
        .onAppear { speedPTRValue = settingsPTRValue.aiPTRVoiceSpeed }
    }
}
