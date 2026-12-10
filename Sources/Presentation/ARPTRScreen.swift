// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI
import ARKit
import Vision
import AVFoundation

@MainActor
final class ARPTRController: ObservableObject {
    enum MessagePTR: String, Identifiable {
        case aimPTR
        case noResultPTR
        case noNetworkPTR
        case moreLightPTR
        case moveAroundPTR
        case startingPTR
        case slowPTR
        case unsupportedPTR

        var id: String { rawValue }

        var textPTRValue: String {
            switch self {
            case .aimPTR: "将镜头对准要翻译的文字"
            case .noResultPTR: "暂未识别到文字，请在画面内对准文字"
            case .noNetworkPTR: "网络不可用，将使用离线词典"
            case .moreLightPTR: "光线不足，请增加亮度"
            case .moveAroundPTR: "移动设备，重新寻找文字"
            case .startingPTR: "正在启动 AR 体验"
            case .slowPTR: "处理较慢，请稍等"
            case .unsupportedPTR: "当前设备不支持 AR 实时翻译"
            }
        }

        var iconPTRValue: String {
            switch self {
            case .aimPTR: "viewfinder"
            case .noResultPTR: "exclamationmark.magnifyingglass"
            case .noNetworkPTR: "wifi.exclamationmark"
            case .moreLightPTR: "sun.max"
            case .moveAroundPTR: "move.3d"
            case .startingPTR: "arkit"
            case .slowPTR: "hourglass"
            case .unsupportedPTR: "arkit"
            }
        }
    }

    @Published var recognizedPTRText = ""
    @Published var translatedPTRText = ""
    @Published var isPTRCardVisible = false
    @Published var isPTRDetecting = false
    @Published var messagePTRValue: MessagePTR = .startingPTR
    @Published var isPTRSupported = ARWorldTrackingConfiguration.isSupported
    @Published var permissionPTRDenied = false
    @Published var modePTRText = true
    @Published var isPTRDemo = false

    private var messageTaskPTRValue: Task<Void, Never>?
    private var lastRecognizedPTRText = ""

    func startPTR() async {
        guard isPTRSupported else {
            showPTRMessage(.unsupportedPTR, durationPTRValue: 6)
            return
        }
        let statusPTRValue = AVCaptureDevice.authorizationStatus(for: .video)
        if statusPTRValue == .authorized {
            showPTRMessage(.startingPTR)
        } else if statusPTRValue == .notDetermined {
            let grantedPTRValue = await AVCaptureDevice.requestAccess(for: .video)
            permissionPTRDenied = !grantedPTRValue
            if grantedPTRValue {
                showPTRMessage(.startingPTR)
            }
        } else {
            permissionPTRDenied = true
        }
    }

    func processPTRFrame(_ pixelBufferPTRValue: CVPixelBuffer) {
        guard !isPTRDetecting, isPTRSupported, !permissionPTRDenied else { return }
        isPTRDetecting = true
        defer { isPTRDetecting = false }
        let requestPTRValue = VNRecognizeTextRequest()
        requestPTRValue.recognitionLevel = .fast
        requestPTRValue.usesLanguageCorrection = false
        requestPTRValue.recognitionLanguages = ["zh-Hans", "en-US"]
        let handlerPTRValue = VNImageRequestHandler(cvPixelBuffer: pixelBufferPTRValue, orientation: .right, options: [:])
        do {
            try handlerPTRValue.perform([requestPTRValue])
            let linesPTRValue = (requestPTRValue.results ?? []).compactMap { $0.topCandidates(1).first?.string }
            let textPTRValue = linesPTRValue.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
            if !textPTRValue.isEmpty {
                recognizedPTRText = textPTRValue
                if textPTRValue != lastRecognizedPTRText {
                    lastRecognizedPTRText = textPTRValue
                    isPTRCardVisible = false
                    showPTRMessage(.aimPTR, durationPTRValue: 2.5)
                }
            }
        } catch {
            // 帧识别失败时保持当前状态。
        }
    }

    func tapPTRDetectedText() {
        guard !recognizedPTRText.isEmpty else {
            showPTRMessage(.noResultPTR)
            return
        }
        isPTRCardVisible = true
    }

    func translatePTRDetected(
        settingsPTRValue: AppPTRSettings,
        servicePTRValue: TranslationPTRService,
        recordsPTRValue: RecordsPTRStore,
        appModelPTRValue: AppPTRModel
    ) {
        let textPTRValue = recognizedPTRText
        guard !textPTRValue.isEmpty else { return }
        guard appModelPTRValue.consumePTRFeatureQuota(.arPTR, paywallReasonPTRValue: .arQuotaPTR) else {
            return
        }
        Task {
            do {
                let requestPTRValue = TranslationPTRRequest(
                    textPTRValue: textPTRValue,
                    sourcePTRLanguageCode: settingsPTRValue.sourcePTRLanguageCode == LanguagePTRCatalog.automaticPTRCode
                        ? "en"
                        : settingsPTRValue.sourcePTRLanguageCode,
                    targetPTRLanguageCode: settingsPTRValue.targetPTRLanguageCode,
                    preferPTROffline: true,
                    modelPTRValue: settingsPTRValue.translationPTRModel,
                    wantsPTRTransliteration: settingsPTRValue.isPTRAITransliterationEnabled
                )
                let responsePTRValue = try await servicePTRValue.translatePTRRequest(
                    requestPTRValue,
                    configurationPTRValue: settingsPTRValue.servicePTRConfiguration
                )
                translatedPTRText = responsePTRValue.translatedPTRText
                _ = await recordsPTRValue.savePTRTranslation(
                    sourcePTRText: textPTRValue,
                    targetPTRText: responsePTRValue.translatedPTRText,
                    sourcePTRLanguage: settingsPTRValue.sourcePTRLanguageCode == LanguagePTRCatalog.automaticPTRCode
                        ? "en"
                        : settingsPTRValue.sourcePTRLanguageCode,
                    targetPTRLanguage: settingsPTRValue.targetPTRLanguageCode,
                    transliterationPTRValue: responsePTRValue.transliteratedPTRText,
                    sourcePTRKind: "ar",
                    enginePTRName: "AR 翻译"
                )
            } catch {
                appModelPTRValue.showPTRBanner(error.localizedDescription, isErrorPTRValue: true)
            }
        }
    }

    func setPTRMode(textPTRValue: Bool) {
        modePTRText = textPTRValue
        recognizedPTRText = ""
        translatedPTRText = ""
        isPTRCardVisible = false
        showPTRMessage(textPTRValue ? .aimPTR : .moveAroundPTR, durationPTRValue: 3)
    }

    func enterPTRDemo() {
        isPTRDemo = true
        recognizedPTRText = "你好，很高兴认识你。\n请问洗手间在哪里？"
        translatedPTRText = ""
        isPTRCardVisible = true
        showPTRMessage(.aimPTR, durationPTRValue: 4)
    }

    func showPTRMessage(_ messagePTRValue: MessagePTR, durationPTRValue: TimeInterval = 4) {
        messageTaskPTRValue?.cancel()
        self.messagePTRValue = messagePTRValue
        messageTaskPTRValue = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(durationPTRValue * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                if self?.messagePTRValue == messagePTRValue {
                    self?.messagePTRValue = .aimPTR
                }
            }
        }
    }
}

struct ARPTRSceneView: UIViewRepresentable {
    let controllerPTRValue: ARPTRController
    let isPTRSupported: Bool

    final class CoordinatorPTR: NSObject, ARSessionDelegate, @unchecked Sendable {
        var onFramePTRValue: ((CVPixelBuffer) -> Void)?
        private var frameCountPTRValue = 0

        func session(_ sessionPTRValue: ARSession, didUpdate framePTRValue: ARFrame) {
            frameCountPTRValue += 1
            guard frameCountPTRValue % 24 == 0 else { return }
            let pixelBufferPTRValue = framePTRValue.capturedImage
            if Thread.isMainThread {
                onFramePTRValue?(pixelBufferPTRValue)
            } else {
                DispatchQueue.main.async { [weak self] in
                    self?.onFramePTRValue?(pixelBufferPTRValue)
                }
            }
        }
    }

    func makeCoordinator() -> CoordinatorPTR {
        CoordinatorPTR()
    }

    func makeUIView(context: Context) -> ARSCNView {
        let viewPTRValue = ARSCNView(frame: .zero)
        viewPTRValue.backgroundColor = .black
        viewPTRValue.automaticallyUpdatesLighting = true
        viewPTRValue.session.delegate = context.coordinator
        context.coordinator.onFramePTRValue = { pixelBufferPTRValue in
            Task { @MainActor in
                controllerPTRValue.processPTRFrame(pixelBufferPTRValue)
            }
        }
        if isPTRSupported {
            let configurationPTRValue = ARWorldTrackingConfiguration()
            configurationPTRValue.planeDetection = []
            viewPTRValue.session.run(configurationPTRValue, options: [.resetTracking, .removeExistingAnchors])
        }
        return viewPTRValue
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {
        context.coordinator.onFramePTRValue = { pixelBufferPTRValue in
            Task { @MainActor in
                controllerPTRValue.processPTRFrame(pixelBufferPTRValue)
            }
        }
    }

    static func dismantleUIView(_ uiView: ARSCNView, coordinator: CoordinatorPTR) {
        uiView.session.pause()
    }
}

struct ARPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @EnvironmentObject private var networkPTRValue: NetworkPTRMonitor
    @Environment(\.ptrPalette) private var palettePTRValue
    @StateObject private var controllerPTRValue = ARPTRController()

    @Namespace private var segmentNamespacePTRValue

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if controllerPTRValue.isPTRSupported && !controllerPTRValue.permissionPTRDenied {
                ARPTRSceneView(controllerPTRValue: controllerPTRValue, isPTRSupported: controllerPTRValue.isPTRSupported)
                    .ignoresSafeArea()
                LinearGradient(
                    colors: [.black.opacity(0.5), .clear, .black.opacity(0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
            VStack(spacing: 0) {
                arTopBarPTR
                messageBubblePTR
                Spacer()
                if !controllerPTRValue.isPTRSupported || controllerPTRValue.permissionPTRDenied {
                    arUnsupportedViewPTR
                } else if controllerPTRValue.isPTRCardVisible {
                    arCardPTR
                } else if !controllerPTRValue.recognizedPTRText.isEmpty {
                    detectedBubblePTR
                }
                Spacer()
                arBottomBarPTR
            }
        }
        .task {
            await controllerPTRValue.startPTR()
        }
        .onChange(of: networkPTRValue.isPTROnline) { newPTRValue in
            if !newPTRValue {
                controllerPTRValue.showPTRMessage(.noNetworkPTR, durationPTRValue: 5)
            }
        }
        .ptrHideSystemNavigation()
    }

    private var arTopBarPTR: some View {
        HStack(spacing: 10) {
            Button {
                appModelPTRValue.navigatePTR(to: .homePTR)
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(.black.opacity(0.35))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("关闭 AR")
            Spacer()
            PTRSegmentControl(
                itemsPTRValue: ["物体", "文本"],
                selectionPTRValue: Binding(
                    get: { controllerPTRValue.modePTRText ? 1 : 0 },
                    set: { controllerPTRValue.setPTRMode(textPTRValue: $0 == 1) }
                ),
                namespacePTRValue: segmentNamespacePTRValue
            )
            .frame(width: 200)
            Spacer()
            Button {
                appModelPTRValue.pushPTR(.languagePTR(isSource: true))
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "character.book.closed")
                    Text(verbatim: settingsPTRValue.targetPTRLanguage.displayPTRName)
                        .font(.system(size: 10, weight: .semibold))
                        .lineLimit(1)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 10)
                .frame(height: 36)
                .background(.black.opacity(0.35))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var messageBubblePTR: some View {
        HStack(spacing: 7) {
            Image(systemName: controllerPTRValue.messagePTRValue.iconPTRValue)
                .font(.system(size: 12, weight: .semibold))
            Text(verbatim: controllerPTRValue.messagePTRValue.textPTRValue)
                .font(.system(size: 12, weight: .semibold))
                .lineLimit(2)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(.black.opacity(0.5))
        .clipShape(Capsule())
        .padding(.top, 10)
        .transition(.opacity.combined(with: .move(edge: .top)))
    }

    private var detectedBubblePTR: some View {
        Button {
            controllerPTRValue.tapPTRDetectedText()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "text.viewfinder")
                    .foregroundStyle(palettePTRValue.actionPTR)
                Text(verbatim: "已识别文字，点按查看")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                Spacer()
                Image(systemName: "chevron.up")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
            }
            .padding(12)
            .background(palettePTRValue.pureBackgroundPTR)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .padding(.horizontal, 20)
        }
        .buttonStyle(.plain)
    }

    private var arCardPTR: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(verbatim: "\(LanguagePTRCatalog.displayPTRName(forPTRCode: settingsPTRValue.sourcePTRLanguageCode)) · 识别结果")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(palettePTRValue.actionPTR)
                Spacer()
                Button {
                    controllerPTRValue.isPTRCardVisible = false
                    controllerPTRValue.translatedPTRText = ""
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                        .frame(width: 26, height: 26)
                        .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("关闭识别卡片")
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text(verbatim: controllerPTRValue.recognizedPTRText)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                        .textSelection(.enabled)
                    if !controllerPTRValue.translatedPTRText.isEmpty {
                        Text(verbatim: controllerPTRValue.translatedPTRText)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(palettePTRValue.actionPTR)
                    }
                }
            }
            .frame(maxHeight: 160)
            HStack(spacing: 10) {
                Button {
                    controllerPTRValue.translatePTRDetected(
                        settingsPTRValue: settingsPTRValue,
                        servicePTRValue: appModelPTRValue.translationPTRValue,
                        recordsPTRValue: recordsPTRValue,
                        appModelPTRValue: appModelPTRValue
                    )
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "character.bubble")
                        Text(verbatim: "翻译这些文字")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background(palettePTRValue.actionPTR)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                Button {
                    UIPasteboard.general.string = controllerPTRValue.recognizedPTRText
                    appModelPTRValue.showPTRBanner("已复制识别文字")
                } label: {
                    Image(systemName: "doc.on.doc")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(palettePTRValue.actionPTR)
                        .frame(width: 38, height: 38)
                        .background(palettePTRValue.actionPTR.opacity(0.1))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .background(palettePTRValue.pureBackgroundPTR)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: .black.opacity(0.25), radius: 18, y: 8)
        .padding(.horizontal, 18)
        .frame(maxWidth: 360)
    }

    private var arUnsupportedViewPTR: some View {
        VStack(spacing: 14) {
            Image(systemName: "arkit")
                .font(.system(size: 40, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
            Text(verbatim: controllerPTRValue.permissionPTRDenied ? "相机权限未开启" : "此设备不支持 AR 实时翻译")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
            Text(verbatim: controllerPTRValue.permissionPTRDenied
                ? "请在系统设置中允许使用相机后再试。"
                : "模拟器或部分设备无法运行 ARKit。你可以返回相机翻译，或查看演示卡片。")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            HStack(spacing: 10) {
                if controllerPTRValue.permissionPTRDenied {
                    Button {
                        if let urlPTRValue = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(urlPTRValue)
                        }
                    } label: {
                        Text(verbatim: "前往设置")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .frame(height: 40)
                            .background(palettePTRValue.actionPTR)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                } else {
                    Button {
                        controllerPTRValue.enterPTRDemo()
                    } label: {
                        Text(verbatim: "查看演示卡片")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .frame(height: 40)
                            .background(palettePTRValue.actionPTR)
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    appModelPTRValue.navigatePTR(to: .cameraPTR)
                } label: {
                    Text(verbatim: "使用相机翻译")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .frame(height: 40)
                        .background(.white.opacity(0.16))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
            if controllerPTRValue.isPTRDemo && controllerPTRValue.isPTRCardVisible {
                arCardPTR
                    .padding(.top, 8)
            }
        }
    }

    private var arBottomBarPTR: some View {
        HStack(spacing: 18) {
            Button {
                appModelPTRValue.showPTRBanner(controllerPTRValue.isPTRDetecting ? "正在识别画面…" : "点击“识别”可立即检查当前画面")
                controllerPTRValue.tapPTRDetectedText()
            } label: {
                Image(systemName: "viewfinder")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(.black.opacity(0.4))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("识别画面文字")
            Button {
                controllerPTRValue.enterPTRDemo()
            } label: {
                VStack(spacing: 3) {
                    Image(systemName: "questionmark.circle")
                    Text(verbatim: "演示")
                        .font(.system(size: 10, weight: .medium))
                }
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(.black.opacity(0.4))
                .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, 22)
    }
}
