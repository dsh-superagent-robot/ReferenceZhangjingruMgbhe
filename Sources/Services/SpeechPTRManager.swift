// Architecture: PortsAndAdapters
// Layer: Data

import Foundation
import AVFoundation
import Speech
import Combine

@MainActor
final class SpeechPTRManager: NSObject, ObservableObject {
    enum StatePTR: String {
        case idlePTR
        case startingPTR
        case recordingPTR
    }

    enum ErrorPTR: LocalizedError {
        case nilRecognizerPTR
        case notAuthorizedToRecognizePTR
        case notPermittedToRecordPTR
        case recognizerUnavailablePTR
        case noSpeechPTR

        var errorDescription: String? {
            switch self {
            case .nilRecognizerPTR: "当前语言暂不支持语音识别"
            case .notAuthorizedToRecognizePTR: "语音识别权限未开启，请前往系统设置允许访问"
            case .notPermittedToRecordPTR: "麦克风权限未开启，请前往系统设置允许访问"
            case .recognizerUnavailablePTR: "语音识别服务暂不可用，请稍后重试"
            case .noSpeechPTR: "没有检测到语音，请再说一次"
            }
        }
    }

    @Published private(set) var statePTRValue: StatePTR = .idlePTR
    @Published private(set) var transcriptPTRValue = ""
    @Published var isPTRFinal = false
    @Published private(set) var levelPTRValue: Double = 0
    @Published var errorPTRValue: String?

    private let audioEnginePTRValue = AVAudioEngine()
    private var recognitionRequestPTRValue: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTaskPTRValue: SFSpeechRecognitionTask?
    private var speechRecognizerPTRValue: SFSpeechRecognizer?
    private let synthesizerPTRValue = AVSpeechSynthesizer()
    private var noSpeechTimerPTRValue: Task<Void, Never>?

    var isPTRRecording: Bool { statePTRValue == .recordingPTR }

    func startPTRRecognition(
        languagePTRCode: String,
        preferOnDevicePTRValue: Bool = true,
        autoStopPTRValue: Bool = true
    ) async {
        guard statePTRValue == .idlePTR else { return }
        statePTRValue = .startingPTR
        transcriptPTRValue = ""
        isPTRFinal = false
        errorPTRValue = nil
        do {
            let speechAuthorizedPTRValue = await Self.requestPTRSpeechAuthorization()
            guard speechAuthorizedPTRValue else { throw ErrorPTR.notAuthorizedToRecognizePTR }
            let recordAuthorizedPTRValue = await Self.requestPTRRecordPermission()
            guard recordAuthorizedPTRValue else { throw ErrorPTR.notPermittedToRecordPTR }

            let localePTRValue = Locale(identifier: LanguagePTRCatalog.languagePTR(forPTRCode: languagePTRCode)?.localePTRIdentifier ?? "en-US")
            guard let recognizerPTRValue = SFSpeechRecognizer(locale: localePTRValue),
                  recognizerPTRValue.isAvailable else {
                throw ErrorPTR.recognizerUnavailablePTR
            }
            speechRecognizerPTRValue = recognizerPTRValue

            let audioSessionPTRValue = AVAudioSession.sharedInstance()
            try audioSessionPTRValue.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
            try audioSessionPTRValue.setActive(true, options: .notifyOthersOnDeactivation)

            let requestPTRValue = SFSpeechAudioBufferRecognitionRequest()
            requestPTRValue.shouldReportPartialResults = true
            if preferOnDevicePTRValue, recognizerPTRValue.supportsOnDeviceRecognition {
                requestPTRValue.requiresOnDeviceRecognition = true
            }
            recognitionRequestPTRValue = requestPTRValue

            let inputNodePTRValue = audioEnginePTRValue.inputNode
            let recordingFormatPTRValue = inputNodePTRValue.outputFormat(forBus: 0)
            inputNodePTRValue.removeTap(onBus: 0)
            inputNodePTRValue.installTap(onBus: 0, bufferSize: 2_048, format: recordingFormatPTRValue) { [weak self] bufferPTRValue, _ in
                requestPTRValue.append(bufferPTRValue)
                if let channelPTRValue = bufferPTRValue.floatChannelData?[0] {
                    let frameLengthPTRValue = Int(bufferPTRValue.frameLength)
                    var sumPTRValue: Float = 0
                    for indexPTRValue in 0..<frameLengthPTRValue {
                        let samplePTRValue = channelPTRValue[indexPTRValue]
                        sumPTRValue += samplePTRValue * samplePTRValue
                    }
                    let rmsPTRValue = sqrt(sumPTRValue / Float(max(frameLengthPTRValue, 1)))
                    let levelPTRValue = Double(min(max(rmsPTRValue * 12, 0), 1))
                    Task { @MainActor [weak self] in
                        self?.levelPTRValue = levelPTRValue
                    }
                }
            }
            audioEnginePTRValue.prepare()
            try audioEnginePTRValue.start()
            statePTRValue = .recordingPTR

            recognitionTaskPTRValue = recognizerPTRValue.recognitionTask(with: requestPTRValue) { [weak self] resultPTRValue, errorPTRValue in
                Task { @MainActor [weak self] in
                    guard let self else { return }
                    if let resultPTRValue {
                        self.transcriptPTRValue = resultPTRValue.bestTranscription.formattedString
                        self.isPTRFinal = resultPTRValue.isFinal
                        if resultPTRValue.isFinal {
                            self.stopPTRRecognition()
                        }
                    }
                    if errorPTRValue != nil, self.statePTRValue == .recordingPTR {
                        self.stopPTRRecognition()
                        if self.transcriptPTRValue.isEmpty {
                            self.errorPTRValue = ErrorPTR.noSpeechPTR.localizedDescription
                        }
                    }
                }
            }
            if autoStopPTRValue {
                noSpeechTimerPTRValue?.cancel()
                noSpeechTimerPTRValue = Task { [weak self] in
                    try? await Task.sleep(nanoseconds: 6_000_000_000)
                    guard !Task.isCancelled else { return }
                    await MainActor.run {
                        guard let self, self.statePTRValue == .recordingPTR, self.transcriptPTRValue.isEmpty else { return }
                        self.stopPTRRecognition()
                        self.errorPTRValue = ErrorPTR.noSpeechPTR.localizedDescription
                    }
                }
            }
        } catch {
            statePTRValue = .idlePTR
            errorPTRValue = error.localizedDescription
            cleanupPTRAudio()
        }
    }

    func stopPTRRecognition() {
        noSpeechTimerPTRValue?.cancel()
        noSpeechTimerPTRValue = nil
        guard statePTRValue != .idlePTR else { return }
        cleanupPTRAudio()
        statePTRValue = .idlePTR
        levelPTRValue = 0
        if !transcriptPTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            isPTRFinal = true
        }
    }

    private func cleanupPTRAudio() {
        if audioEnginePTRValue.isRunning {
            audioEnginePTRValue.stop()
        }
        audioEnginePTRValue.inputNode.removeTap(onBus: 0)
        recognitionRequestPTRValue?.endAudio()
        recognitionTaskPTRValue?.cancel()
        recognitionTaskPTRValue = nil
        recognitionRequestPTRValue = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func speakPTR(textPTRValue: String, languagePTRCode: String, speedPTRValue: Double = 50) {
        guard !textPTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        guard languagePTRCode != LanguagePTRCatalog.automaticPTRCode else { return }
        guard let languagePTRValue = LanguagePTRCatalog.languagePTR(forPTRCode: languagePTRCode) else { return }
        let audioSessionPTRValue = AVAudioSession.sharedInstance()
        try? audioSessionPTRValue.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? audioSessionPTRValue.setActive(true)
        if synthesizerPTRValue.isSpeaking {
            synthesizerPTRValue.stopSpeaking(at: .immediate)
        }
        let utterancePTRValue = AVSpeechUtterance(string: textPTRValue)
        utterancePTRValue.voice = AVSpeechSynthesisVoice(language: languagePTRValue.localePTRIdentifier)
            ?? AVSpeechSynthesisVoice(language: LanguagePTRCatalog.languagePTR(forPTRCode: "en")?.localePTRIdentifier)
        let ratePTRValue = Float(min(max(speedPTRValue / 100.0, 0.1), 1.0))
        utterancePTRValue.rate = ratePTRValue
        utterancePTRValue.pitchMultiplier = 1.0
        synthesizerPTRValue.speak(utterancePTRValue)
    }

    func stopPTRSpeaking() {
        synthesizerPTRValue.stopSpeaking(at: .immediate)
    }

    static func requestPTRSpeechAuthorization() async -> Bool {
        await withCheckedContinuation { continuationPTRValue in
            SFSpeechRecognizer.requestAuthorization { statusPTRValue in
                continuationPTRValue.resume(returning: statusPTRValue == .authorized)
            }
        }
    }

    static func requestPTRRecordPermission() async -> Bool {
        await withCheckedContinuation { continuationPTRValue in
            AVAudioSession.sharedInstance().requestRecordPermission { grantedPTRValue in
                continuationPTRValue.resume(returning: grantedPTRValue)
            }
        }
    }
}
