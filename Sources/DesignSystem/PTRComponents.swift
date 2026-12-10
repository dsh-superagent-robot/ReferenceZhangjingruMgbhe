// Architecture: PortsAndAdapters
// Layer: Presentation / DesignSystem

import SwiftUI
import SafariServices

private struct PTRPaletteKey: EnvironmentKey {
    static let defaultValue = ThemePTRPalette(
        themePTRIdentifier: ThemePTRPalette.defaultPTRIdentifier,
        appearancePTRDark: false
    )
}

extension EnvironmentValues {
    var ptrPalette: ThemePTRPalette {
        get { self[PTRPaletteKey.self] }
        set { self[PTRPaletteKey.self] = newValue }
    }
}

extension View {
    func ptrHideSystemNavigation() -> some View {
        self
            .toolbar(.hidden, for: .navigationBar)
            .navigationBarBackButtonHidden(true)
    }

    func ptrScreenBackground(_ palettePTRValue: ThemePTRPalette) -> some View {
        self.background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
    }
}

struct PTRScreenHeader<TrailingPTRContent: View>: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @Environment(\.dismiss) private var dismissPTRValue
    @Environment(\.ptrPalette) private var palettePTRValue

    let titlePTRValue: String
    var subtitlePTRValue: String?
    var showsPTRMenu: Bool
    var showsPTRBack: Bool
    @ViewBuilder var trailingPTRContent: () -> TrailingPTRContent

    init(
        titlePTRValue: String,
        subtitlePTRValue: String? = nil,
        showsPTRMenu: Bool = false,
        showsPTRBack: Bool = false,
        @ViewBuilder trailingPTRContent: @escaping () -> TrailingPTRContent
    ) {
        self.titlePTRValue = titlePTRValue
        self.subtitlePTRValue = subtitlePTRValue
        self.showsPTRMenu = showsPTRMenu
        self.showsPTRBack = showsPTRBack
        self.trailingPTRContent = trailingPTRContent
    }

    var body: some View {
        HStack(spacing: 12) {
            if showsPTRBack {
                Button {
                    dismissPTRValue()
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(width: 40, height: 40)
                        .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.back")
                .accessibilityLabel("返回")
            } else if showsPTRMenu && !appModelPTRValue.isPTRPad {
                Button {
                    appModelPTRValue.isSidebarPTROpen = true
                } label: {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(width: 40, height: 40)
                        .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.menu")
                .accessibilityLabel("打开菜单")
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                    .lineLimit(1)
                if let subtitlePTRValue {
                    Text(verbatim: subtitlePTRValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            trailingPTRContent()
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }
}

struct PTRCard<ContentPTRValue: View>: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    var cornerPTRRadius: CGFloat = 20
    @ViewBuilder var contentPTRValue: () -> ContentPTRValue

    var body: some View {
        contentPTRValue()
            .padding(16)
            .background(palettePTRValue.pureBackgroundPTR)
            .clipShape(RoundedRectangle(cornerRadius: cornerPTRRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerPTRRadius, style: .continuous)
                    .stroke(palettePTRValue.separatorPTR.opacity(0.5), lineWidth: 0.5)
            )
    }
}

struct PTRPrimaryButton: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    let titlePTRValue: String
    var systemPTRImage: String?
    var isLoadingPTRValue: Bool = false
    var isEnabledPTRValue: Bool = true
    var fillsPTRWidth: Bool = true
    let actionPTRValue: () -> Void

    var body: some View {
        Button(action: actionPTRValue) {
            HStack(spacing: 8) {
                if isLoadingPTRValue {
                    ProgressView()
                        .tint(.white)
                } else if let systemPTRImage {
                    Image(systemName: systemPTRImage)
                        .font(.system(size: 16, weight: .semibold))
                }
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 17, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: fillsPTRWidth ? .infinity : nil)
            .frame(height: 52)
            .padding(.horizontal, fillsPTRWidth ? 0 : 24)
            .background(
                LinearGradient(
                    colors: [palettePTRValue.actionPTR, palettePTRValue.colorPTR(.actionIndigoPTR)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .opacity(isEnabledPTRValue ? 1 : 0.45)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabledPTRValue || isLoadingPTRValue)
    }
}

struct PTRGlassIconButton: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    let systemPTRImage: String
    var labelPTRValue: String?
    var isPTRActive = false
    let actionPTRValue: () -> Void

    var body: some View {
        Button(action: actionPTRValue) {
            Image(systemName: systemPTRImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(isPTRActive ? Color.white : palettePTRValue.primaryTextPTR)
                .frame(width: 44, height: 44)
                .background(
                    Circle().fill(
                        isPTRActive
                            ? palettePTRValue.actionPTR
                            : palettePTRValue.colorPTR(.tertiaryFillPTR)
                    )
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: labelPTRValue ?? systemPTRImage))
    }
}

struct PTRSegmentControl: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    let itemsPTRValue: [String]
    @Binding var selectionPTRValue: Int
    var namespacePTRValue: Namespace.ID

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(itemsPTRValue.enumerated()), id: \.offset) { indexPTRValue, itemPTRValue in
                Button {
                    withAnimation(.snappy(duration: 0.22)) {
                        selectionPTRValue = indexPTRValue
                    }
                } label: {
                    Text(verbatim: itemPTRValue)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(
                            selectionPTRValue == indexPTRValue
                                ? .white
                                : palettePTRValue.colorPTR(.labelSecondaryPTR)
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                        .background {
                            if selectionPTRValue == indexPTRValue {
                                Capsule(style: .continuous)
                                    .fill(palettePTRValue.actionPTR)
                                    .matchedGeometryEffect(id: "ptr.segment", in: namespacePTRValue)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(palettePTRValue.colorPTR(.tertiaryFillPTR))
        .clipShape(Capsule(style: .continuous))
    }
}

struct PTRSearchBar: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    @Binding var textPTRValue: String
    var placeholderPTRValue: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
            TextField(text: $textPTRValue) {
                Text(verbatim: placeholderPTRValue)
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .foregroundStyle(palettePTRValue.primaryTextPTR)
            if !textPTRValue.isEmpty {
                Button {
                    textPTRValue = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("清除搜索")
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 42)
        .background(palettePTRValue.pureBackgroundPTR)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct PTREmptyStateView: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    let systemPTRImage: String
    let titlePTRValue: String
    let messagePTRValue: String
    var actionPTRTitle: String?
    var actionPTRValue: (() -> Void)?

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: systemPTRImage)
                .font(.system(size: 42, weight: .medium))
                .foregroundStyle(palettePTRValue.actionPTR.opacity(0.75))
            Text(verbatim: titlePTRValue)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(palettePTRValue.primaryTextPTR)
                .multilineTextAlignment(.center)
            Text(verbatim: messagePTRValue)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            if let actionPTRTitle, let actionPTRValue {
                Button(action: actionPTRValue) {
                    Text(verbatim: actionPTRTitle)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .padding(.horizontal, 18)
                        .frame(height: 40)
                        .background(palettePTRValue.actionPTR.opacity(0.12))
                        .clipShape(Capsule(style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 44)
    }
}

struct PTRSettingsRow<TrailingPTRValue: View>: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    let systemPTRImage: String
    let titlePTRValue: String
    var subtitlePTRValue: String?
    var tintPTRValue: Color?
    var showsPTRChevron = false
    @ViewBuilder var trailingPTRValue: () -> TrailingPTRValue

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemPTRImage)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tintPTRValue ?? palettePTRValue.actionPTR)
                .frame(width: 30, height: 30)
                .background((tintPTRValue ?? palettePTRValue.actionPTR).opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: titlePTRValue)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                if let subtitlePTRValue {
                    Text(verbatim: subtitlePTRValue)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 8)
            trailingPTRValue()
            if showsPTRChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }
}

struct PTRBannerPTR: Identifiable, Equatable {
    let id = UUID()
    var messagePTRValue: String
    var isPTRError: Bool
}

struct PTRBannerView: View {
    @Environment(\.ptrPalette) private var palettePTRValue
    let bannerPTRValue: PTRBannerPTR

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: bannerPTRValue.isPTRError ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                .foregroundStyle(.white)
            Text(verbatim: bannerPTRValue.messagePTRValue)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(bannerPTRValue.isPTRError ? palettePTRValue.errorPTR : palettePTRValue.successPTR)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: Color.black.opacity(0.16), radius: 12, y: 6)
        .padding(.horizontal, 16)
        .accessibilityIdentifier("ptr.banner")
    }
}

struct PTRSharePTRItem: Identifiable {
    let id = UUID()
    var itemsPTRValue: [Any]
}

struct PTRShareSheet: UIViewControllerRepresentable {
    let itemsPTRValue: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: itemsPTRValue, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct PTRSafariView: UIViewControllerRepresentable {
    let urlPTRValue: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: urlPTRValue)
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}


extension PTRScreenHeader where TrailingPTRContent == EmptyView {
    init(
        titlePTRValue: String,
        subtitlePTRValue: String? = nil,
        showsPTRMenu: Bool = false,
        showsPTRBack: Bool = false
    ) {
        self.init(
            titlePTRValue: titlePTRValue,
            subtitlePTRValue: subtitlePTRValue,
            showsPTRMenu: showsPTRMenu,
            showsPTRBack: showsPTRBack,
            trailingPTRContent: { EmptyView() }
        )
    }
}
