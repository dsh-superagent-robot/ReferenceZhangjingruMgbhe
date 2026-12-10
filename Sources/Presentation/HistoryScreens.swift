// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI
import UIKit

struct HistoryPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @Environment(\.ptrPalette) private var palettePTRValue

    let initialPTRTab: Int
    @State private var tabPTRValue: Int
    @State private var searchPTRText = ""
    @State private var isPTRSelecting = false
    @State private var selectedPTRIDs: Set<UUID> = []
    @State private var confirmingPTRDelete = false
    @State private var confirmingPTRClear = false
    @State private var pendingPTRDeleteIDs: [UUID] = []

    init(initialPTRTab: Int) {
        self.initialPTRTab = initialPTRTab
        _tabPTRValue = State(initialValue: initialPTRTab)
    }

    private var sourcePTRRecords: [RecordsPTRRecord] {
        tabPTRValue == 0 ? recordsPTRValue.historyPTRRecords : recordsPTRValue.favoritePTRRecords
    }

    private var filteredPTRRecords: [RecordsPTRRecord] {
        let queryPTRValue = searchPTRText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !queryPTRValue.isEmpty else { return sourcePTRRecords }
        return sourcePTRRecords.filter { EditPTRRules.matchesPTRSearch($0, queryPTRValue: queryPTRValue) }
    }

    private var titlePTRValue: String {
        tabPTRValue == 0 ? "历史记录" : "我的收藏"
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: titlePTRValue, subtitlePTRValue: "\(filteredPTRRecords.count) 条记录", showsPTRMenu: true) {
                HStack(spacing: 8) {
                    Button {
                        appModelPTRValue.navigatePTR(to: .translatePTR)
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(palettePTRValue.actionPTR)
                            .frame(width: 36, height: 36)
                            .background(palettePTRValue.actionPTR.opacity(0.12))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("新建翻译")
                    Menu {
                        Button {
                            withAnimation { isPTRSelecting = true }
                        } label: {
                            Label("选择", systemImage: "checkmark.circle")
                        }
                        Button {
                            exportPTRRecords(filteredPTRRecords, titlePTRValue: titlePTRValue)
                        } label: {
                            Label("导出全部", systemImage: "square.and.arrow.up")
                        }
                        Button(role: .destructive) {
                            if tabPTRValue == 0 {
                                confirmingPTRClear = true
                            } else {
                                pendingPTRDeleteIDs = filteredPTRRecords.map(\.id)
                                confirmingPTRDelete = true
                            }
                        } label: {
                            Label(tabPTRValue == 0 ? "清空历史" : "删除全部收藏", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                            .frame(width: 36, height: 36)
                            .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                            .clipShape(Circle())
                    }
                    .accessibilityIdentifier("ptr.history.more")
                }
            }

            VStack(spacing: 10) {
                PTRSegmentControl(
                    itemsPTRValue: ["历史", "收藏"],
                    selectionPTRValue: $tabPTRValue,
                    namespacePTRValue: historySegmentNamespacePTR
                )
                .onChange(of: tabPTRValue) { _ in
                    selectedPTRIDs = []
                    isPTRSelecting = false
                }
                PTRSearchBar(textPTRValue: $searchPTRText, placeholderPTRValue: "搜索原文或译文")
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)

            if filteredPTRRecords.isEmpty {
                ScrollView {
                    if !searchPTRText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        PTREmptyStateView(
                            systemPTRImage: "magnifyingglass",
                            titlePTRValue: "没有找到相关记录",
                            messagePTRValue: "检查拼写或尝试新的搜索。"
                        )
                    } else if tabPTRValue == 1 {
                        PTREmptyStateView(
                            systemPTRImage: "star",
                            titlePTRValue: "你的收藏会出现在这里",
                            messagePTRValue: "在译文结果中点击收藏，即可随时回顾。",
                            actionPTRTitle: "去翻译",
                            actionPTRValue: { appModelPTRValue.navigatePTR(to: .translatePTR) }
                        )
                    } else {
                        PTREmptyStateView(
                            systemPTRImage: "clock.arrow.circlepath",
                            titlePTRValue: "创建第一条翻译记录",
                            messagePTRValue: "完成一次翻译后，记录会自动出现在这里。",
                            actionPTRTitle: "开始翻译",
                            actionPTRValue: { appModelPTRValue.navigatePTR(to: .translatePTR) }
                        )
                    }
                }
                Spacer(minLength: 0)
            } else {
                List {
                    ForEach(filteredPTRRecords) { recordPTRValue in
                        recordRowPTR(recordPTRValue)
                            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    pendingPTRDeleteIDs = [recordPTRValue.id]
                                    confirmingPTRDelete = true
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                                Button {
                                    Task { await recordsPTRValue.favoritePTRRecord(recordPTRValue) }
                                } label: {
                                    Label(
                                        recordPTRValue.recordPTRIsFavorite ? "取消收藏" : "收藏",
                                        systemImage: recordPTRValue.recordPTRIsFavorite ? "star.slash" : "star"
                                    )
                                }
                                .tint(palettePTRValue.colorPTR(.actionOrangePTR))
                            }
                            .contextMenu {
                                Button {
                                    UIPasteboard.general.string = recordPTRValue.recordPTRTargetText
                                    appModelPTRValue.showPTRBanner("译文已复制")
                                } label: {
                                    Label("复制译文", systemImage: "doc.on.doc")
                                }
                                Button {
                                    sharePTRRecord(recordPTRValue)
                                } label: {
                                    Label("分享", systemImage: "square.and.arrow.up")
                                }
                                Button(role: .destructive) {
                                    pendingPTRDeleteIDs = [recordPTRValue.id]
                                    confirmingPTRDelete = true
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                            }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if isPTRSelecting {
                selectionToolbarPTR
            }
        }
        .confirmationDialog("删除记录", isPresented: $confirmingPTRDelete, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                deletePTRRecords(withPTRIDs: pendingPTRDeleteIDs)
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text(verbatim: "确定删除选中的 \(pendingPTRDeleteIDs.count) 条记录吗？")
        }
        .confirmationDialog("清空历史记录", isPresented: $confirmingPTRClear, titleVisibility: .visible) {
            Button("清空历史", role: .destructive) {
                Task {
                    _ = await recordsPTRValue.clearPTRHistory()
                    pendingPTRDeleteIDs = []
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text(verbatim: "历史记录会被清空，收藏的记录会保留。")
        }
    }

    @Namespace private var historySegmentNamespacePTR

    private func recordRowPTR(_ recordPTRValue: RecordsPTRRecord) -> some View {
        Button {
            if isPTRSelecting {
                if selectedPTRIDs.contains(recordPTRValue.id) {
                    selectedPTRIDs.remove(recordPTRValue.id)
                } else {
                    selectedPTRIDs.insert(recordPTRValue.id)
                }
            } else {
                appModelPTRValue.pushPTR(.readingPTR(recordPTRValue.id))
            }
        } label: {
            HStack(alignment: .top, spacing: 10) {
                if isPTRSelecting {
                    Image(systemName: selectedPTRIDs.contains(recordPTRValue.id) ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(selectedPTRIDs.contains(recordPTRValue.id)
                            ? palettePTRValue.actionPTR
                            : palettePTRValue.colorPTR(.labelTertiaryPTR))
                        .padding(.top, 14)
                }
                VStack(alignment: .leading, spacing: 7) {
                    HStack(spacing: 6) {
                        Text(verbatim: "\(LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRSourceLanguage)) → \(LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRTargetLanguage))")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(palettePTRValue.actionPTR)
                        Spacer()
                        if recordPTRValue.recordPTRIsFavorite {
                            Image(systemName: "star.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(palettePTRValue.colorPTR(.actionOrangePTR))
                        }
                        Text(verbatim: Self.dateFormatterPTR.string(from: recordPTRValue.recordPTRDateCreated))
                            .font(.system(size: 10))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                    }
                    Text(verbatim: recordPTRValue.recordPTRSourceText)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Text(verbatim: recordPTRValue.recordPTRTargetText)
                        .font(.system(size: 14))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    HStack(spacing: 6) {
                        Image(systemName: sourceKindPTRIcon(recordPTRValue.recordPTRSourceKind))
                            .font(.system(size: 9))
                        Text(verbatim: sourceKindPTRName(recordPTRValue.recordPTRSourceKind))
                            .font(.system(size: 10))
                        Spacer()
                        if !recordPTRValue.recordPTREngineName.isEmpty {
                            Text(verbatim: recordPTRValue.recordPTREngineName)
                                .font(.system(size: 9))
                        }
                    }
                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                }
            }
            .padding(14)
            .background(palettePTRValue.pureBackgroundPTR)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("ptr.history.row.\(recordPTRValue.id.uuidString)")
    }

    private var selectionToolbarPTR: some View {
        HStack(spacing: 12) {
            Text(verbatim: "已选 \(selectedPTRIDs.count) 条")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(palettePTRValue.primaryTextPTR)
            Spacer()
            selectionActionPTR(titlePTRValue: "导出", iconPTRValue: "square.and.arrow.up") {
                exportPTRRecords(sourcePTRRecords.filter { selectedPTRIDs.contains($0.id) }, titlePTRValue: "已选译文")
            }
            selectionActionPTR(titlePTRValue: "删除", iconPTRValue: "trash", isDestructivePTRValue: true) {
                pendingPTRDeleteIDs = Array(selectedPTRIDs)
                confirmingPTRDelete = true
            }
            selectionActionPTR(titlePTRValue: "取消", iconPTRValue: "xmark") {
                selectedPTRIDs = []
                isPTRSelecting = false
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(palettePTRValue.pureBackgroundPTR)
    }

    private func selectionActionPTR(
        titlePTRValue: String,
        iconPTRValue: String,
        isDestructivePTRValue: Bool = false,
        actionPTRValue: @escaping () -> Void
    ) -> some View {
        Button(action: actionPTRValue) {
            VStack(spacing: 3) {
                Image(systemName: iconPTRValue)
                    .font(.system(size: 15, weight: .medium))
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 9, weight: .medium))
            }
            .foregroundStyle(isDestructivePTRValue ? palettePTRValue.errorPTR : palettePTRValue.primaryTextPTR)
            .frame(width: 46)
        }
        .buttonStyle(.plain)
    }

    private func deletePTRRecords(withPTRIDs identifiersPTRValue: [UUID]) {
        let recordsToDeletePTRValue = recordsPTRValue.snapshotPTRValue.storedPTRRecords
            .filter { identifiersPTRValue.contains($0.id) }
        Task {
            _ = await recordsPTRValue.deletePTRRecords(recordsToDeletePTRValue)
            selectedPTRIDs.subtract(identifiersPTRValue)
            pendingPTRDeleteIDs = []
            if isPTRSelecting && selectedPTRIDs.isEmpty {
                isPTRSelecting = false
            }
        }
    }

    private func sharePTRRecord(_ recordPTRValue: RecordsPTRRecord) {
        let textPTRValue = """
        \(recordPTRValue.recordPTRSourceText) \(recordPTRValue.recordPTRTargetText)
        \(LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRSourceLanguage))
        \(LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRTargetLanguage))

        来自「随身翻译器」
        """
        appModelPTRValue.presentPTRShare([textPTRValue])
    }

    private func exportPTRRecords(_ recordsPTRValue: [RecordsPTRRecord], titlePTRValue: String) {
        guard !recordsPTRValue.isEmpty else {
            appModelPTRValue.showPTRBanner("没有可导出的记录", isErrorPTRValue: true)
            return
        }
        guard let urlPTRValue = PDFPTRExporter.makePTRPDF(
            groupsPTRValue: PDFPTRExporter.groupPTRRecords(recordsPTRValue),
            filePTRName: "随身翻译器-\(titlePTRValue)"
        ) else {
            appModelPTRValue.showPTRBanner("导出失败，请稍后重试", isErrorPTRValue: true)
            return
        }
        appModelPTRValue.presentPTRShare([urlPTRValue])
    }

    private func sourceKindPTRName(_ kindPTRValue: String) -> String {
        switch kindPTRValue {
        case "camera": "相机"
        case "voice": "语音"
        case "conversation": "对话"
        case "ar": "AR"
        case "news": "新闻"
        default: "文本"
        }
    }

    private func sourceKindPTRIcon(_ kindPTRValue: String) -> String {
        switch kindPTRValue {
        case "camera": "camera"
        case "voice": "mic"
        case "conversation": "person.2.wave.2"
        case "ar": "arkit"
        case "news": "newspaper"
        default: "text.bubble"
        }
    }

    private static let dateFormatterPTR: DateFormatter = {
        let formatterPTRValue = DateFormatter()
        formatterPTRValue.locale = Locale(identifier: "zh_CN")
        formatterPTRValue.dateFormat = "MM月dd日 HH:mm"
        return formatterPTRValue
    }()
}

struct ReadingModePTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var speechPTRValue: SpeechPTRManager
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue

    let recordPTRIdentifier: UUID
    @State private var confirmingPTRDelete = false
    @State private var isPTREditing = false

    private var recordPTRValue: RecordsPTRRecord? {
        recordsPTRValue.recordPTR(forPTRIdentifier: recordPTRIdentifier)
    }

    var body: some View {
        VStack(spacing: 0) {
            PTRScreenHeader(titlePTRValue: "阅读模式", showsPTRBack: true) {
                Button {
                    isPTREditing = true
                } label: {
                    Image(systemName: "square.and.pencil")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .frame(width: 36, height: 36)
                        .background(palettePTRValue.actionPTR.opacity(0.12))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("编辑记录")
            }
            if let recordPTRValue {
                ScrollView {
                    VStack(spacing: 14) {
                        readingCardPTR(
                            labelPTRValue: LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRSourceLanguage),
                            textPTRValue: recordPTRValue.recordPTRSourceText,
                            isSourcePTRValue: true,
                            transliterationPTRValue: "",
                            meaningPTRValue: ""
                        )
                        readingCardPTR(
                            labelPTRValue: LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRTargetLanguage),
                            textPTRValue: recordPTRValue.recordPTRTargetText,
                            isSourcePTRValue: false,
                            transliterationPTRValue: recordPTRValue.recordPTRTransliteration,
                            meaningPTRValue: recordPTRValue.recordPTRMeaning
                        )
                        HStack(spacing: 10) {
                            readingActionPTR(iconPTRValue: "doc.on.doc", titlePTRValue: "复制") {
                                UIPasteboard.general.string = recordPTRValue.recordPTRTargetText
                                appModelPTRValue.showPTRBanner("译文已复制")
                            }
                            readingActionPTR(
                                iconPTRValue: recordPTRValue.recordPTRIsFavorite ? "star.slash" : "star",
                                titlePTRValue: recordPTRValue.recordPTRIsFavorite ? "取消收藏" : "收藏"
                            ) {
                                Task { await recordsPTRValue.favoritePTRRecord(recordPTRValue) }
                            }
                            readingActionPTR(iconPTRValue: "trash", titlePTRValue: "删除", isDestructivePTRValue: true) {
                                confirmingPTRDelete = true
                            }
                            readingActionPTR(iconPTRValue: "square.and.arrow.up", titlePTRValue: "分享") {
                                sharePTR(recordPTRValue)
                            }
                            readingActionPTR(iconPTRValue: "play.fill", titlePTRValue: "朗读") {
                                speechPTRValue.speakPTR(
                                    textPTRValue: recordPTRValue.recordPTRTargetText,
                                    languagePTRCode: recordPTRValue.recordPTRTargetLanguage,
                                    speedPTRValue: settingsPTRValue.aiPTRVoiceSpeed
                                )
                            }
                        }
                        .padding(.top, 4)
                        Button {
                            exportPTRSinglePDF(recordPTRValue)
                        } label: {
                            Label("导出为 PDF", systemImage: "doc.richtext")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        }
                        .buttonStyle(.plain)
                        .padding(.bottom, 24)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                }
            } else {
                PTREmptyStateView(
                    systemPTRImage: "doc.questionmark",
                    titlePTRValue: "记录已不存在",
                    messagePTRValue: "它可能已被删除。",
                    actionPTRTitle: "返回",
                    actionPTRValue: { dismissPTRValue() }
                )
                Spacer()
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .ptrHideSystemNavigation()
        .confirmationDialog("删除这条记录？", isPresented: $confirmingPTRDelete, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                Task {
                    if let recordPTRValue {
                        _ = await recordsPTRValue.deletePTRRecord(recordPTRValue)
                        dismissPTRValue()
                    }
                }
            }
            Button("取消", role: .cancel) {}
        }
        .sheet(isPresented: $isPTREditing) {
            if let recordPTRValue {
                EditorPTRScreen(currentPTRRecord: recordPTRValue, canPTRRemove: true)
                    .environmentObject(recordsPTRValue)
                    .environmentObject(appModelPTRValue)
            }
        }
    }

    private func readingCardPTR(
        labelPTRValue: String,
        textPTRValue: String,
        isSourcePTRValue: Bool,
        transliterationPTRValue: String,
        meaningPTRValue: String
    ) -> some View {
        PTRCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(verbatim: isSourcePTRValue ? "原文 · \(labelPTRValue)" : "译文 · \(labelPTRValue)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(isSourcePTRValue
                            ? palettePTRValue.colorPTR(.labelSecondaryPTR)
                            : palettePTRValue.actionPTR)
                    Spacer()
                }
                Text(verbatim: textPTRValue)
                    .font(.system(size: isSourcePTRValue ? 17 : 22, weight: isSourcePTRValue ? .regular : .semibold))
                    .foregroundStyle(isSourcePTRValue
                        ? palettePTRValue.colorPTR(.labelSecondaryPTR)
                        : palettePTRValue.primaryTextPTR)
                    .textSelection(.enabled)
                    .fixedSize(horizontal: false, vertical: true)
                if !transliterationPTRValue.isEmpty {
                    Text(verbatim: transliterationPTRValue)
                        .font(.system(size: 13))
                        .italic()
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                }
                if !meaningPTRValue.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(verbatim: "含义")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(palettePTRValue.colorPTR(.actionPurplePTR))
                        Text(verbatim: meaningPTRValue)
                            .font(.system(size: 14))
                            .foregroundStyle(palettePTRValue.primaryTextPTR)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(palettePTRValue.colorPTR(.actionPurplePTR).opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
    }

    private func readingActionPTR(
        iconPTRValue: String,
        titlePTRValue: String,
        isDestructivePTRValue: Bool = false,
        actionPTRValue: @escaping () -> Void
    ) -> some View {
        Button(action: actionPTRValue) {
            VStack(spacing: 4) {
                Image(systemName: iconPTRValue)
                    .font(.system(size: 15, weight: .medium))
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 9, weight: .medium))
            }
            .foregroundStyle(isDestructivePTRValue ? palettePTRValue.errorPTR : palettePTRValue.actionPTR)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(palettePTRValue.pureBackgroundPTR)
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func sharePTR(_ recordPTRValue: RecordsPTRRecord) {
        let sourceNamePTRValue = LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRSourceLanguage)
        let targetNamePTRValue = LanguagePTRCatalog.displayPTRName(forPTRCode: recordPTRValue.recordPTRTargetLanguage)
        let textPTRValue = "\(recordPTRValue.recordPTRSourceText) \(recordPTRValue.recordPTRTargetText)\n\(sourceNamePTRValue)\n\(targetNamePTRValue)\n\n来自「随身翻译器」"
        appModelPTRValue.presentPTRShare([textPTRValue])
    }

    private func exportPTRSinglePDF(_ recordPTRValue: RecordsPTRRecord) {
        guard let urlPTRValue = PDFPTRExporter.makePTRPDF(
            groupsPTRValue: PDFPTRExporter.groupPTRRecords([recordPTRValue]),
            filePTRName: "随身翻译器-译文"
        ) else {
            appModelPTRValue.showPTRBanner("导出失败，请稍后重试", isErrorPTRValue: true)
            return
        }
        appModelPTRValue.presentPTRShare([urlPTRValue])
    }
}

struct EditorPTRScreen: View {
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue

    let currentPTRRecord: RecordsPTRRecord
    let canPTRRemove: Bool
    @State private var sourcePTRValue: String
    @State private var targetPTRValue: String
    @State private var savingPTRValue = false
    @State private var operationPTRError: String?
    @State private var confirmingPTRRemoval = false

    init(currentPTRRecord: RecordsPTRRecord, canPTRRemove: Bool) {
        self.currentPTRRecord = currentPTRRecord
        self.canPTRRemove = canPTRRemove
        _sourcePTRValue = State(initialValue: currentPTRRecord.recordPTRSourceText)
        _targetPTRValue = State(initialValue: currentPTRRecord.recordPTRTargetText)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(verbatim: "编辑记录")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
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
                VStack(alignment: .leading, spacing: 14) {
                    PTRCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(verbatim: "原文")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            TextEditor(text: $sourcePTRValue)
                                .font(.system(size: 16))
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 100)
                                .foregroundStyle(palettePTRValue.primaryTextPTR)
                        }
                    }
                    PTRCard {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(verbatim: "译文")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            TextEditor(text: $targetPTRValue)
                                .font(.system(size: 16))
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 100)
                                .foregroundStyle(palettePTRValue.primaryTextPTR)
                        }
                    }
                    if let operationPTRError {
                        Text(verbatim: operationPTRError)
                            .font(.system(size: 12))
                            .foregroundStyle(palettePTRValue.errorPTR)
                    }
                    PTRPrimaryButton(
                        titlePTRValue: "保存",
                        isLoadingPTRValue: savingPTRValue,
                        isEnabledPTRValue: !savingPTRValue,
                        actionPTRValue: savePTR
                    )
                    if canPTRRemove {
                        Button(role: .destructive) {
                            confirmingPTRRemoval = true
                        } label: {
                            Text(verbatim: "删除记录")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(palettePTRValue.errorPTR)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .presentationDetents([.large])
        .confirmationDialog("删除此记录？", isPresented: $confirmingPTRRemoval, titleVisibility: .visible) {
            Button("删除", role: .destructive) {
                Task {
                    _ = await recordsPTRValue.deletePTRRecord(currentPTRRecord)
                    dismissPTRValue()
                }
            }
            Button("取消", role: .cancel) {}
        }
    }

    private func savePTR() {
        guard !savingPTRValue else { return }
        savingPTRValue = true
        operationPTRError = nil
        var recordPTRValue = currentPTRRecord
        recordPTRValue.recordPTRSourceText = sourcePTRValue
        recordPTRValue.recordPTRTargetText = targetPTRValue
        recordPTRValue.recordPTRDateUpdated = Date()
        Task {
            defer { savingPTRValue = false }
            if await recordsPTRValue.applyPTRChange(.savePTRRecord(recordPTRValue)) {
                dismissPTRValue()
            } else {
                operationPTRError = recordsPTRValue.noticePTRValue
            }
        }
    }
}
