// Architecture: PortsAndAdapters
// Layer: Presentation

import SwiftUI
import AVFoundation
import PhotosUI
import Photos

@MainActor
final class CameraPTRController: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {
    enum StatePTR: Equatable {
        case notDeterminedPTR
        case readyPTR
        case accessDeniedPTR
        case noDevicePTR
    }

    enum FlashPTRMode: Int, CaseIterable {
        case offPTR = 0
        case onPTR = 1
        case autoPTR = 2

        var iconPTRName: String {
            switch self {
            case .offPTR: "bolt.slash"
            case .onPTR: "bolt.fill"
            case .autoPTR: "bolt.badge.a"
            }
        }

        var displayPTRName: String {
            switch self {
            case .offPTR: "关闭闪光灯"
            case .onPTR: "打开闪光灯"
            case .autoPTR: "自动闪光灯"
            }
        }
    }

    @Published private(set) var statePTRValue: StatePTR = .notDeterminedPTR
    @Published private(set) var flashPTRValue: FlashPTRMode = .offPTR
    @Published private(set) var isPTRCapturing = false
    @Published private(set) var isPTRUsingFrontCamera = false
    @Published var capturedPTRImage: UIImage?
    @Published var errorPTRMessage: String?

    let sessionPTRValue = AVCaptureSession()
    private let photoOutputPTRValue = AVCapturePhotoOutput()
    private var videoInputPTRValue: AVCaptureDeviceInput?
    private var hasPTRConfigured = false

    override init() {
        super.init()
    }

    func preparePTR() async {
        let statusPTRValue = AVCaptureDevice.authorizationStatus(for: .video)
        switch statusPTRValue {
        case .authorized:
            statePTRValue = .readyPTR
            configurePTRSession()
        case .notDetermined:
            let grantedPTRValue = await AVCaptureDevice.requestAccess(for: .video)
            if grantedPTRValue {
                statePTRValue = .readyPTR
                configurePTRSession()
            } else {
                statePTRValue = .accessDeniedPTR
            }
        case .denied, .restricted:
            statePTRValue = .accessDeniedPTR
        @unknown default:
            statePTRValue = .accessDeniedPTR
        }
    }

    private func configurePTRSession() {
        guard !hasPTRConfigured else {
            startPTRSession()
            return
        }
        guard let devicePTRValue = Self.cameraPTRDevice(frontPTRValue: isPTRUsingFrontCamera) else {
            statePTRValue = .noDevicePTR
            return
        }
        do {
            let inputPTRValue = try AVCaptureDeviceInput(device: devicePTRValue)
            sessionPTRValue.beginConfiguration()
            sessionPTRValue.sessionPreset = .photo
            if let existingPTRValue = videoInputPTRValue {
                sessionPTRValue.removeInput(existingPTRValue)
            }
            guard sessionPTRValue.canAddInput(inputPTRValue) else {
                sessionPTRValue.commitConfiguration()
                statePTRValue = .noDevicePTR
                return
            }
            sessionPTRValue.addInput(inputPTRValue)
            videoInputPTRValue = inputPTRValue
            if !sessionPTRValue.outputs.contains(photoOutputPTRValue) {
                guard sessionPTRValue.canAddOutput(photoOutputPTRValue) else {
                    sessionPTRValue.commitConfiguration()
                    statePTRValue = .noDevicePTR
                    return
                }
                sessionPTRValue.addOutput(photoOutputPTRValue)
            }
            sessionPTRValue.commitConfiguration()
            hasPTRConfigured = true
            statePTRValue = .readyPTR
            startPTRSession()
        } catch {
            statePTRValue = .noDevicePTR
            errorPTRMessage = "相机初始化失败，请稍后重试。"
        }
    }

    private static func cameraPTRDevice(frontPTRValue: Bool) -> AVCaptureDevice? {
        let positionPTRValue: AVCaptureDevice.Position = frontPTRValue ? .front : .back
        let discoveryPTRValue = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.builtInWideAngleCamera, .builtInDualCamera, .builtInTripleCamera],
            mediaType: .video,
            position: positionPTRValue
        )
        return discoveryPTRValue.devices.first
            ?? AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: positionPTRValue)
    }

    func startPTRSession() {
        guard statePTRValue == .readyPTR, !sessionPTRValue.isRunning else { return }
        sessionPTRValue.startRunning()
    }

    func stopPTRSession() {
        if sessionPTRValue.isRunning {
            sessionPTRValue.stopRunning()
        }
    }

    func cyclePTRFlash() {
        flashPTRValue = FlashPTRMode(rawValue: (flashPTRValue.rawValue + 1) % 3) ?? .offPTR
    }

    func togglePTRCamera() {
        guard statePTRValue == .readyPTR else { return }
        isPTRUsingFrontCamera.toggle()
        hasPTRConfigured = false
        configurePTRSession()
    }

    func capturePTRPhoto(savePTRToLibrary: Bool) {
        guard statePTRValue == .readyPTR, !isPTRCapturing else { return }
        isPTRCapturing = true
        let settingsPTRValue = AVCapturePhotoSettings()
        if let devicePTRValue = videoInputPTRValue?.device, devicePTRValue.hasFlash {
            switch flashPTRValue {
            case .onPTR: settingsPTRValue.flashMode = .on
            case .autoPTR: settingsPTRValue.flashMode = .auto
            case .offPTR: settingsPTRValue.flashMode = .off
            }
        }
        photoOutputPTRValue.capturePhoto(with: settingsPTRValue, delegate: self)
    }

    nonisolated func photoOutput(
        _ outputPTRValue: AVCapturePhotoOutput,
        didFinishProcessingPhoto photoPTRValue: AVCapturePhoto,
        error: Error?
    ) {
        guard error == nil,
              let dataPTRValue = photoPTRValue.fileDataRepresentation(),
              let imagePTRValue = UIImage(data: dataPTRValue) else {
            Task { @MainActor [weak self] in
                self?.isPTRCapturing = false
                self?.errorPTRMessage = "拍摄失败，请重试。"
            }
            return
        }
        Task { @MainActor [weak self] in
            guard let self else { return }
            self.isPTRCapturing = false
            self.capturedPTRImage = imagePTRValue
        }
    }

    nonisolated func savePTRImageToLibrary(_ imagePTRValue: UIImage) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { statusPTRValue in
            guard statusPTRValue == .authorized || statusPTRValue == .limited else { return }
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: imagePTRValue)
            }
        }
    }
}

struct CameraPTRPreview: UIViewRepresentable {
    let sessionPTRValue: AVCaptureSession

    final class PreviewViewPTR: UIView {
        override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
        var previewLayerPTRValue: AVCaptureVideoPreviewLayer {
            layer as! AVCaptureVideoPreviewLayer
        }
    }

    func makeUIView(context: Context) -> PreviewViewPTR {
        let viewPTRValue = PreviewViewPTR()
        viewPTRValue.backgroundColor = .black
        viewPTRValue.previewLayerPTRValue.session = sessionPTRValue
        viewPTRValue.previewLayerPTRValue.videoGravity = .resizeAspectFill
        return viewPTRValue
    }

    func updateUIView(_ uiView: PreviewViewPTR, context: Context) {
        uiView.previewLayerPTRValue.session = sessionPTRValue
    }
}

struct CameraResultPTRValue: Identifiable {
    let id = UUID()
    let recognizedPTRText: String
    let translatedPTRText: String
    let transliterationPTRValue: String
    let sourcePTRLanguageCode: String
    let targetPTRLanguageCode: String
    let savePTRHistory: Bool
    let sourcePTRImage: UIImage?
}

struct CameraPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var recordsPTRValue: RecordsPTRStore
    @Environment(\.ptrPalette) private var palettePTRValue
    @StateObject private var cameraPTRValue = CameraPTRController()
    @State private var cropPTRImage: CropPTRSource?
    @State private var resultPTRValue: CameraResultPTRValue?
    @State private var photoPickerPTRItem: PhotosPickerItem?
    @State private var isPTRShowingPhotoPicker = false

    var body: some View {
        cameraCorePTR
            .task {
            await cameraPTRValue.preparePTR()
        }
        .onDisappear {
            cameraPTRValue.stopPTRSession()
        }
        .onChange(of: cameraPTRValue.capturedPTRImage) { newPTRValue in
            guard let newPTRValue else { return }
            cameraPTRValue.capturedPTRImage = nil
            if settingsPTRValue.savePTRCameraToLibrary {
                cameraPTRValue.savePTRImageToLibrary(newPTRValue)
            }
            cropPTRImage = CropPTRSource(imagePTRValue: newPTRValue, savePTRHistory: true)
        }
        .fullScreenCover(item: $cropPTRImage) { sourcePTRValue in
            CameraCropPTRScreen(
                sourcePTRValue: sourcePTRValue,
                onFinishPTRValue: { resultPTRValue in
                    cropPTRImage = nil
                    handlePTRResult(resultPTRValue)
                },
                onCancelPTRValue: {
                    cropPTRImage = nil
                }
            )
            .environmentObject(appModelPTRValue)
            .environmentObject(settingsPTRValue)
            .environment(\.ptrPalette, palettePTRValue)
        }
        .sheet(item: $resultPTRValue) { resultPTRValue in
            CameraResultPTRSheet(resultPTRValue: resultPTRValue)
                .environmentObject(settingsPTRValue)
                .environmentObject(appModelPTRValue)
                .environment(\.ptrPalette, palettePTRValue)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(34)
                .presentationBackground(.ultraThinMaterial)
                .preferredColorScheme(.dark)
        }
        .photosPicker(isPresented: $isPTRShowingPhotoPicker, selection: $photoPickerPTRItem, matching: .images)
        .onChange(of: photoPickerPTRItem) { newPTRValue in
            guard let newPTRValue else { return }
            Task {
                if let dataPTRValue = try? await newPTRValue.loadTransferable(type: Data.self),
                   let imagePTRValue = UIImage(data: dataPTRValue) {
                    cropPTRImage = CropPTRSource(imagePTRValue: imagePTRValue, savePTRHistory: true)
                } else {
                    appModelPTRValue.showPTRBanner("无法读取所选图片", isErrorPTRValue: true)
                }
                photoPickerPTRItem = nil
            }
        }
        .onChange(of: cameraPTRValue.errorPTRMessage) { newPTRValue in
            if let newPTRValue {
                appModelPTRValue.showPTRBanner(newPTRValue, isErrorPTRValue: true)
                cameraPTRValue.errorPTRMessage = nil
            }
        }
        .ptrHideSystemNavigation()
    }

    private var cameraCorePTR: some View {
        ZStack {
            cameraBackdropPTR
            VStack(spacing: 0) {
                cameraTopBarPTR
                Spacer()
                cameraOverlayStatePTR
                Spacer()
                cameraBottomBarPTR
            }
        }
    }

    @ViewBuilder
    private var cameraBackdropPTR: some View {
        Color.black.ignoresSafeArea()
        if cameraPTRValue.statePTRValue == .readyPTR {
            CameraPTRPreview(sessionPTRValue: cameraPTRValue.sessionPTRValue)
                .ignoresSafeArea()
            LinearGradient(
                colors: [.black.opacity(0.55), .clear, .black.opacity(0.65)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
        } else {
            palettePTRValue.backgroundGradientPTR.ignoresSafeArea()
        }
    }

    @ViewBuilder
    private var cameraOverlayStatePTR: some View {
        switch cameraPTRValue.statePTRValue {
        case .accessDeniedPTR:
            cameraPermissionOverlayPTR
        case .noDevicePTR:
            cameraUnavailableOverlayPTR
        case .notDeterminedPTR:
            ProgressView("正在启动相机…")
                .foregroundStyle(.white)
        case .readyPTR:
            EmptyView()
        }
    }

    private var cameraTopBarPTR: some View {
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
            .accessibilityLabel("关闭相机")
            Spacer()
            Button {
                appModelPTRValue.pushPTR(.languagePTR(isSource: true))
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "character.book.closed")
                    Text(verbatim: "\(settingsPTRValue.sourcePTRLanguage.displayPTRName) → \(settingsPTRValue.targetPTRLanguage.displayPTRName)")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .frame(height: 36)
                .background(.black.opacity(0.35))
                .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ptr.camera.languages")
            Spacer()
            if cameraPTRValue.statePTRValue == .readyPTR {
                Button {
                    cameraPTRValue.cyclePTRFlash()
                } label: {
                    Image(systemName: cameraPTRValue.flashPTRValue.iconPTRName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(.black.opacity(0.35))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(cameraPTRValue.flashPTRValue.displayPTRName)
                Button {
                    cameraPTRValue.togglePTRCamera()
                } label: {
                    Image(systemName: "arrow.triangle.2.circlepath.camera")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(.black.opacity(0.35))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("切换前后摄像头")
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var cameraPermissionOverlayPTR: some View {
        VStack(spacing: 14) {
            Image(systemName: "camera.fill")
                .font(.system(size: 38, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
            Text(verbatim: "相机访问被拒绝")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
            Text(verbatim: "请在系统设置中允许「随身翻译器」使用相机。")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            HStack(spacing: 12) {
                Button {
                    if let urlPTRValue = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(urlPTRValue)
                    }
                } label: {
                    Text(verbatim: "前往设置")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 42)
                        .background(palettePTRValue.actionPTR)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                Button {
                    isPTRShowingPhotoPicker = true
                } label: {
                    Text(verbatim: "从相册导入")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 42)
                        .background(.white.opacity(0.16))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                Button {
                    if let imagePTRValue = UIImage(named: "SampleCameraText") {
                        cropPTRImage = CropPTRSource(imagePTRValue: imagePTRValue, savePTRHistory: true)
                    }
                } label: {
                    Text(verbatim: "使用示例图片")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 42)
                        .background(.white.opacity(0.16))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.camera.sample")
            }
        }
    }

    private var cameraUnavailableOverlayPTR: some View {
        VStack(spacing: 14) {
            Image(systemName: "camera.metering.unknown")
                .font(.system(size: 38, weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
            Text(verbatim: "相机不可用")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
            Text(verbatim: "当前设备没有可用的摄像头。你可以从相册导入图片，或使用内置示例图片体验拍照翻译。")
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            HStack(spacing: 12) {
                Button {
                    isPTRShowingPhotoPicker = true
                } label: {
                    Text(verbatim: "从相册导入")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 42)
                        .background(palettePTRValue.actionPTR)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.camera.photoPicker")
                Button {
                    if let imagePTRValue = UIImage(named: "SampleCameraText") {
                        cropPTRImage = CropPTRSource(imagePTRValue: imagePTRValue, savePTRHistory: true)
                    } else {
                        appModelPTRValue.showPTRBanner("示例图片不可用", isErrorPTRValue: true)
                    }
                } label: {
                    Text(verbatim: "使用示例图片")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 42)
                        .background(.white.opacity(0.16))
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("ptr.camera.sample")
            }
        }
    }

    private var cameraBottomBarPTR: some View {
        HStack {
            Button {
                isPTRShowingPhotoPicker = true
            } label: {
                Image(systemName: "photo.on.rectangle")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 52, height: 52)
                    .background(.black.opacity(0.35))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("从相册选择")
            Spacer()
            Button {
                cameraPTRValue.capturePTRPhoto(savePTRToLibrary: settingsPTRValue.savePTRCameraToLibrary)
            } label: {
                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.85), lineWidth: 4)
                        .frame(width: 78, height: 78)
                    Circle()
                        .fill(.white)
                        .frame(width: 62, height: 62)
                    if cameraPTRValue.isPTRCapturing {
                        ProgressView()
                            .tint(.black)
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(cameraPTRValue.statePTRValue != .readyPTR)
            .accessibilityLabel("拍摄照片")
            .accessibilityIdentifier("ptr.camera.shutter")
            Spacer()
            Button {
                appModelPTRValue.navigatePTR(to: .arPTR)
            } label: {
                VStack(spacing: 3) {
                    Image(systemName: "arkit")
                        .font(.system(size: 20, weight: .medium))
                    Text(verbatim: "AR")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(width: 52, height: 52)
                .background(.black.opacity(0.35))
                .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("打开 AR 翻译")
        }
        .padding(.horizontal, 30)
        .padding(.bottom, 22)
    }

    private func handlePTRResult(_ resultPTRValue: CameraResultPTRValue) {
        self.resultPTRValue = resultPTRValue
        if resultPTRValue.savePTRHistory {
            Task {
                _ = await recordsPTRValue.savePTRTranslation(
                    sourcePTRText: resultPTRValue.recognizedPTRText,
                    targetPTRText: resultPTRValue.translatedPTRText,
                    sourcePTRLanguage: resultPTRValue.sourcePTRLanguageCode,
                    targetPTRLanguage: resultPTRValue.targetPTRLanguageCode,
                    transliterationPTRValue: resultPTRValue.transliterationPTRValue,
                    sourcePTRKind: "camera",
                    enginePTRName: "相机翻译"
                )
            }
        }
    }
}

struct CropPTRSource: Identifiable {
    let id = UUID()
    let imagePTRValue: UIImage
    let savePTRHistory: Bool
}

struct CameraCropPTRScreen: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue

    let sourcePTRValue: CropPTRSource
    let onFinishPTRValue: (CameraResultPTRValue) -> Void
    let onCancelPTRValue: () -> Void

    @State private var quadPTRValue = QuadPTRPoints.defaultPTRValue
    @State private var isPTRProcessing = false
    @State private var errorPTRMessage: String?
    @State private var showPTRLanguageSheet = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    onCancelPTRValue()
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(palettePTRValue.primaryTextPTR)
                        .frame(width: 38, height: 38)
                        .background(palettePTRValue.colorPTR(.quaternaryFillPTR))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("返回")
                Spacer()
                Button {
                    showPTRLanguageSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Text(verbatim: settingsPTRValue.sourcePTRLanguage.displayPTRName)
                            .font(.system(size: 12, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10))
                        Text(verbatim: settingsPTRValue.targetPTRLanguage.displayPTRName)
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(palettePTRValue.primaryTextPTR)
                    .padding(.horizontal, 12)
                    .frame(height: 36)
                    .background(palettePTRValue.pureBackgroundPTR)
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
                Spacer()
                Color.clear.frame(width: 38, height: 38)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)

            GeometryReader { geometryPTRValue in
                let rectPTRValue = imageRectPTR(
                    containerPTRSize: geometryPTRValue.size,
                    imagePTRSize: sourcePTRValue.imagePTRValue.size
                )
                ZStack {
                    Image(uiImage: sourcePTRValue.imagePTRValue)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    cropOverlayPTR(imageRectPTRValue: rectPTRValue, containerPTRSize: geometryPTRValue.size)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, 10)

            VStack(spacing: 8) {
                if let errorPTRMessage {
                    Text(verbatim: errorPTRMessage)
                        .font(.system(size: 12))
                        .foregroundStyle(palettePTRValue.errorPTR)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }
                HStack {
                    Button {
                        onCancelPTRValue()
                    } label: {
                        Text(verbatim: "返回")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(palettePTRValue.colorPTR(.labelSecondaryPTR))
                            .padding(.horizontal, 18)
                            .frame(height: 44)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    PTRPrimaryButton(
                        titlePTRValue: isPTRProcessing ? "识别中…" : "翻译",
                        systemPTRImage: "character.bubble",
                        isLoadingPTRValue: isPTRProcessing,
                        isEnabledPTRValue: !isPTRProcessing,
                        fillsPTRWidth: false,
                        actionPTRValue: translatePTR
                    )
                    .accessibilityIdentifier("ptr.crop.translate")
                }
                .padding(.horizontal, 16)
                Text(verbatim: "拖动四角调整识别区域，点击翻译开始识别。")
                    .font(.system(size: 10))
                    .foregroundStyle(palettePTRValue.colorPTR(.labelTertiaryPTR))
                    .padding(.bottom, 8)
            }
        }
        .background(palettePTRValue.backgroundGradientPTR.ignoresSafeArea())
        .sheet(isPresented: $showPTRLanguageSheet) {
            LanguagePTRScreen(initialPTRIsSource: true)
                .environmentObject(appModelPTRValue)
                .environmentObject(settingsPTRValue)
                .environment(\.ptrPalette, palettePTRValue)
        }
    }

    private func cropOverlayPTR(imageRectPTRValue: CGRect, containerPTRSize: CGSize) -> some View {
        let sizePTRValue = imageRectPTRValue.size
        let originPTRValue = imageRectPTRValue.origin
        return ZStack {
            Path { pathPTRValue in
                let pointsPTRValue = quadScreenPTRPoints(imageRectPTRValue)
                pathPTRValue.addLines(pointsPTRValue)
                pathPTRValue.closeSubpath()
            }
            .stroke(palettePTRValue.actionPTR, style: StrokeStyle(lineWidth: 2, lineJoin: .round))
            .background(
                Path { pathPTRValue in
                    pathPTRValue.addRect(CGRect(origin: .zero, size: containerPTRSize))
                    let pointsPTRValue = quadScreenPTRPoints(imageRectPTRValue)
                    pathPTRValue.addLines(pointsPTRValue)
                    pathPTRValue.closeSubpath()
                }
                .fill(Color.black.opacity(0.45), style: FillStyle(eoFill: true))
            )
            ForEach(0..<4, id: \.self) { indexPTRValue in
                cornerHandlePTR(indexPTRValue: indexPTRValue, imageRectPTRValue: imageRectPTRValue)
            }
            Circle()
                .stroke(palettePTRValue.actionPTR.opacity(0.7), lineWidth: 1)
                .frame(width: 22, height: 22)
                .position(
                    x: originPTRValue.x + (quadPTRValue.topLeftPTRValue.x + quadPTRValue.bottomRightPTRValue.x) / 2 * sizePTRValue.width,
                    y: originPTRValue.y + (quadPTRValue.topLeftPTRValue.y + quadPTRValue.bottomRightPTRValue.y) / 2 * sizePTRValue.height
                )
                .allowsHitTesting(false)
        }
    }

    private func quadScreenPTRPoints(_ imageRectPTRValue: CGRect) -> [CGPoint] {
        [
            CGPoint(x: imageRectPTRValue.minX + quadPTRValue.topLeftPTRValue.x * imageRectPTRValue.width,
                    y: imageRectPTRValue.minY + quadPTRValue.topLeftPTRValue.y * imageRectPTRValue.height),
            CGPoint(x: imageRectPTRValue.minX + quadPTRValue.topRightPTRValue.x * imageRectPTRValue.width,
                    y: imageRectPTRValue.minY + quadPTRValue.topRightPTRValue.y * imageRectPTRValue.height),
            CGPoint(x: imageRectPTRValue.minX + quadPTRValue.bottomRightPTRValue.x * imageRectPTRValue.width,
                    y: imageRectPTRValue.minY + quadPTRValue.bottomRightPTRValue.y * imageRectPTRValue.height),
            CGPoint(x: imageRectPTRValue.minX + quadPTRValue.bottomLeftPTRValue.x * imageRectPTRValue.width,
                    y: imageRectPTRValue.minY + quadPTRValue.bottomLeftPTRValue.y * imageRectPTRValue.height)
        ]
    }

    private func imageRectPTR(containerPTRSize: CGSize, imagePTRSize: CGSize) -> CGRect {
        guard imagePTRSize.width > 0, imagePTRSize.height > 0 else {
            return CGRect(origin: .zero, size: containerPTRSize)
        }
        let scalePTRValue = min(containerPTRSize.width / imagePTRSize.width, containerPTRSize.height / imagePTRSize.height)
        let fittedPTRSize = CGSize(
            width: imagePTRSize.width * scalePTRValue,
            height: imagePTRSize.height * scalePTRValue
        )
        return CGRect(
            x: (containerPTRSize.width - fittedPTRSize.width) / 2,
            y: (containerPTRSize.height - fittedPTRSize.height) / 2,
            width: fittedPTRSize.width,
            height: fittedPTRSize.height
        )
    }

    private func cornerHandlePTR(indexPTRValue: Int, imageRectPTRValue: CGRect) -> some View {
        let pointPTRValue = cornerPTRPoint(indexPTRValue)
        return Circle()
            .fill(.white)
            .overlay(Circle().stroke(palettePTRValue.actionPTR, lineWidth: 2))
            .frame(width: 26, height: 26)
            .shadow(color: .black.opacity(0.3), radius: 3)
            .position(
                x: imageRectPTRValue.minX + pointPTRValue.x * imageRectPTRValue.width,
                y: imageRectPTRValue.minY + pointPTRValue.y * imageRectPTRValue.height
            )
            .gesture(
                DragGesture()
                    .onChanged { valuePTRValue in
                        let newXPTRValue = min(max((valuePTRValue.location.x - imageRectPTRValue.minX) / max(imageRectPTRValue.width, 1), 0), 1)
                        let newYPTRValue = min(max((valuePTRValue.location.y - imageRectPTRValue.minY) / max(imageRectPTRValue.height, 1), 0), 1)
                        switch indexPTRValue {
                        case 0:
                            quadPTRValue.topLeftPTRValue = CGPoint(
                                x: min(newXPTRValue, quadPTRValue.topRightPTRValue.x - 0.05),
                                y: min(newYPTRValue, quadPTRValue.bottomLeftPTRValue.y - 0.05)
                            )
                        case 1:
                            quadPTRValue.topRightPTRValue = CGPoint(
                                x: max(newXPTRValue, quadPTRValue.topLeftPTRValue.x + 0.05),
                                y: min(newYPTRValue, quadPTRValue.bottomRightPTRValue.y - 0.05)
                            )
                        case 2:
                            quadPTRValue.bottomRightPTRValue = CGPoint(
                                x: max(newXPTRValue, quadPTRValue.bottomLeftPTRValue.x + 0.05),
                                y: max(newYPTRValue, quadPTRValue.topRightPTRValue.y + 0.05)
                            )
                        default:
                            quadPTRValue.bottomLeftPTRValue = CGPoint(
                                x: min(newXPTRValue, quadPTRValue.bottomRightPTRValue.x - 0.05),
                                y: max(newYPTRValue, quadPTRValue.topLeftPTRValue.y + 0.05)
                            )
                        }
                    }
            )
    }

    private func cornerPTRPoint(_ indexPTRValue: Int) -> CGPoint {
        switch indexPTRValue {
        case 0: quadPTRValue.topLeftPTRValue
        case 1: quadPTRValue.topRightPTRValue
        case 2: quadPTRValue.bottomRightPTRValue
        default: quadPTRValue.bottomLeftPTRValue
        }
    }

    private func translatePTR() {
        guard !isPTRProcessing else { return }
        guard settingsPTRValue.sourcePTRLanguageCode != LanguagePTRCatalog.automaticPTRCode else {
            errorPTRMessage = "请先选择源语言后再进行文字识别。"
            return
        }
        guard let croppedPTRValue = ImagePTRProcessor.cropPTRImage(sourcePTRValue.imagePTRValue, quadPTRValue: quadPTRValue) else {
            errorPTRMessage = "无法裁剪图片，请调整识别区域后重试。"
            return
        }
        isPTRProcessing = true
        errorPTRMessage = nil
        Task {
            defer { isPTRProcessing = false }
            do {
                let ocrPTRValue = try await appModelPTRValue.ocrPTRValue.recognizePTRText(
                    inPTRImage: croppedPTRValue,
                    sourcePTRLanguage: settingsPTRValue.sourcePTRLanguage,
                    configurationPTRValue: settingsPTRValue.servicePTRConfiguration
                )
                let requestPTRValue = TranslationPTRRequest(
                    textPTRValue: ocrPTRValue.textPTRValue,
                    sourcePTRLanguageCode: settingsPTRValue.sourcePTRLanguageCode,
                    targetPTRLanguageCode: settingsPTRValue.targetPTRLanguageCode,
                    preferPTROffline: settingsPTRValue.isPTROnDeviceTranslationEnabled,
                    modelPTRValue: settingsPTRValue.translationPTRModel,
                    wantsPTRTransliteration: settingsPTRValue.isPTRAITransliterationEnabled
                )
                let responsePTRValue = try await appModelPTRValue.translationPTRValue.translatePTRRequest(
                    requestPTRValue,
                    configurationPTRValue: settingsPTRValue.servicePTRConfiguration
                )
                let resultPTRValue = CameraResultPTRValue(
                    recognizedPTRText: ocrPTRValue.textPTRValue,
                    translatedPTRText: responsePTRValue.translatedPTRText,
                    transliterationPTRValue: responsePTRValue.transliteratedPTRText,
                    sourcePTRLanguageCode: settingsPTRValue.sourcePTRLanguageCode,
                    targetPTRLanguageCode: settingsPTRValue.targetPTRLanguageCode,
                    savePTRHistory: sourcePTRValue.savePTRHistory,
                    sourcePTRImage: sourcePTRValue.imagePTRValue
                )
                onFinishPTRValue(resultPTRValue)
            } catch {
                errorPTRMessage = error.localizedDescription
            }
        }
    }
}

struct CameraResultPTRSheet: View {
    @EnvironmentObject private var appModelPTRValue: AppPTRModel
    @EnvironmentObject private var settingsPTRValue: AppPTRSettings
    @EnvironmentObject private var speechPTRValue: SpeechPTRManager
    @Environment(\.ptrPalette) private var palettePTRValue
    @Environment(\.dismiss) private var dismissPTRValue
    let resultPTRValue: CameraResultPTRValue

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(verbatim: "\(LanguagePTRCatalog.displayPTRName(forPTRCode: resultPTRValue.sourcePTRLanguageCode)) → \(LanguagePTRCatalog.displayPTRName(forPTRCode: resultPTRValue.targetPTRLanguageCode))")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                Button {
                    speechPTRValue.speakPTR(
                        textPTRValue: resultPTRValue.translatedPTRText,
                        languagePTRCode: resultPTRValue.targetPTRLanguageCode,
                        speedPTRValue: settingsPTRValue.aiPTRVoiceSpeed
                    )
                } label: {
                    Image(systemName: "play.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(.white.opacity(0.16))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
                Spacer()
                Button {
                    dismissPTRValue()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.8))
                        .frame(width: 30, height: 30)
                        .background(.white.opacity(0.12))
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text(verbatim: resultPTRValue.translatedPTRText)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(.white)
                        .textSelection(.enabled)
                    if !resultPTRValue.transliterationPTRValue.isEmpty {
                        Text(verbatim: resultPTRValue.transliterationPTRValue)
                            .font(.system(size: 13))
                            .italic()
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    Text(verbatim: "点按空白处关闭")
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.45))
                        .padding(.top, 8)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(Color.black.opacity(0.25))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .padding(18)
        .background(.clear)
        .onTapGesture {
            dismissPTRValue()
        }
    }
}
