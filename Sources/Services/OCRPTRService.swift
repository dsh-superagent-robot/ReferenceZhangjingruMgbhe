// Architecture: PortsAndAdapters
// Layer: Data

import Foundation
import UIKit
import Vision

enum OCRPTRError: Int, Error, LocalizedError, CaseIterable {
    case networkPTR = 0
    case noResultPTR = 1
    case langNotAvailablePTR = 2
    case imageInvalidPTR = 3
    case serverPTR = 4
    case unauthorizedPTR = 5
    case quotaPTR = 6
    case timeoutPTR = 7
    case unsupportedProviderPTR = 8
    case cancelledPTR = 9

    var errorDescription: String? {
        switch self {
        case .networkPTR: "网络不可用，无法进行文字识别"
        case .noResultPTR: "没有识别到文字，请调整拍摄角度后重试"
        case .langNotAvailablePTR: "当前语言暂不支持文字识别，请更换源语言"
        case .imageInvalidPTR: "图片无法读取，请重新选择"
        case .serverPTR: "文字识别服务暂时不可用"
        case .unauthorizedPTR: "文字识别服务未授权，请检查服务密钥"
        case .quotaPTR: "文字识别额度已用完，请稍后重试"
        case .timeoutPTR: "文字识别超时，请重试"
        case .unsupportedProviderPTR: "未配置可用的文字识别服务"
        case .cancelledPTR: "文字识别已取消"
        }
    }
}

struct OCRPTRResult: Sendable {
    var textPTRValue: String
    var providerPTRName: String
}

struct OCRPTRService: Sendable {
    let sessionPTRValue: URLSession

    init(sessionPTRValue: URLSession? = nil) {
        if let sessionPTRValue {
            self.sessionPTRValue = sessionPTRValue
        } else {
            let configurationPTRValue = URLSessionConfiguration.ephemeral
            configurationPTRValue.timeoutIntervalForRequest = 60
            self.sessionPTRValue = URLSession(configuration: configurationPTRValue)
        }
    }

    func recognizePTRText(
        inPTRImage imagePTRValue: UIImage,
        sourcePTRLanguage: LanguagePTRValue,
        configurationPTRValue: ServicePTRConfiguration
    ) async throws -> OCRPTRResult {
        guard sourcePTRLanguage.codePTRValue != LanguagePTRCatalog.automaticPTRCode else {
            throw OCRPTRError.langNotAvailablePTR
        }
        if configurationPTRValue.ocrPTRProvider == "google",
           configurationPTRValue.hasPTRGoogleCredential {
            do {
                let textPTRValue = try await googlePTRRecognize(
                    imagePTRValue,
                    languagePTRValue: sourcePTRLanguage,
                    keyPTRValue: configurationPTRValue.googlePTRAPIKey
                )
                if !textPTRValue.isEmpty { return OCRPTRResult(textPTRValue: textPTRValue, providerPTRName: "Google") }
            } catch {
                // 云端失败时回退到系统端上识别，保证相机链路可用。
            }
        }
        if configurationPTRValue.ocrPTRProvider == "microsoft",
           configurationPTRValue.hasPTRMicrosoftCredential {
            do {
                let textPTRValue = try await microsoftPTRRecognize(
                    imagePTRValue,
                    languagePTRValue: sourcePTRLanguage,
                    configurationPTRValue: configurationPTRValue
                )
                if !textPTRValue.isEmpty { return OCRPTRResult(textPTRValue: textPTRValue, providerPTRName: "Microsoft") }
            } catch {
                // 回退到系统端上识别。
            }
        }
        let textPTRValue = try recognizePTRVision(imagePTRValue, languagePTRValue: sourcePTRLanguage)
        guard !textPTRValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw OCRPTRError.noResultPTR
        }
        return OCRPTRResult(textPTRValue: textPTRValue, providerPTRName: "设备端识别")
    }

    private func recognizePTRVision(_ imagePTRValue: UIImage, languagePTRValue: LanguagePTRValue) throws -> String {
        guard let cgImagePTRValue = imagePTRValue.cgImage else { throw OCRPTRError.imageInvalidPTR }
        let requestPTRValue = VNRecognizeTextRequest()
        requestPTRValue.recognitionLevel = .accurate
        requestPTRValue.usesLanguageCorrection = true
        requestPTRValue.recognitionLanguages = [languagePTRValue.localePTRIdentifier, "en-US"]
        let handlerPTRValue = VNImageRequestHandler(cgImage: cgImagePTRValue, orientation: .up, options: [:])
        do {
            try handlerPTRValue.perform([requestPTRValue])
        } catch {
            throw OCRPTRError.serverPTR
        }
        let observationsPTRValue = requestPTRValue.results ?? []
        let linesPTRValue = observationsPTRValue.compactMap { $0.topCandidates(1).first?.string }
        return linesPTRValue.joined(separator: "\n")
    }

    private func googlePTRRecognize(
        _ imagePTRValue: UIImage,
        languagePTRValue: LanguagePTRValue,
        keyPTRValue: String
    ) async throws -> String {
        guard let dataPTRValue = imagePTRValue.jpegData(compressionQuality: 0.2) else {
            throw OCRPTRError.imageInvalidPTR
        }
        guard let urlPTRValue = URL(string: "https://vision.googleapis.com/v1/images:annotate?key=\(keyPTRValue)") else {
            throw OCRPTRError.networkPTR
        }
        var requestPTRValue = URLRequest(url: urlPTRValue)
        requestPTRValue.httpMethod = "POST"
        requestPTRValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestPTRValue.timeoutInterval = 60
        let payloadPTRValue: [String: Any] = [
            "requests": [[
                "image": ["content": dataPTRValue.base64EncodedString()],
                "features": [["type": "TEXT_DETECTION"]],
                "imageContext": ["languageHints": [languagePTRValue.codePTRGoogle]]
            ]]
        ]
        requestPTRValue.httpBody = try JSONSerialization.data(withJSONObject: payloadPTRValue)
        let (responseDataPTRValue, responsePTRValue) = try await sessionPTRValue.data(for: requestPTRValue)
        guard let httpPTRValue = responsePTRValue as? HTTPURLResponse else { throw OCRPTRError.networkPTR }
        if httpPTRValue.statusCode == 401 || httpPTRValue.statusCode == 403 { throw OCRPTRError.unauthorizedPTR }
        if httpPTRValue.statusCode == 429 { throw OCRPTRError.quotaPTR }
        guard httpPTRValue.statusCode == 200 else { throw OCRPTRError.serverPTR }
        guard let jsonPTRValue = try? JSONSerialization.jsonObject(with: responseDataPTRValue) as? [String: Any],
              let responsesPTRValue = jsonPTRValue["responses"] as? [[String: Any]],
              let fullTextPTRValue = responsesPTRValue.first?["fullTextAnnotation"] as? [String: Any],
              let textPTRValue = fullTextPTRValue["text"] as? String else {
            throw OCRPTRError.noResultPTR
        }
        return textPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func microsoftPTRRecognize(
        _ imagePTRValue: UIImage,
        languagePTRValue: LanguagePTRValue,
        configurationPTRValue: ServicePTRConfiguration
    ) async throws -> String {
        guard let dataPTRValue = imagePTRValue.jpegData(compressionQuality: 0.7) else {
            throw OCRPTRError.imageInvalidPTR
        }
        let regionPTRValue = configurationPTRValue.microsoftPTRRegion.isEmpty
            ? "global"
            : configurationPTRValue.microsoftPTRRegion
        let hostPTRValue = regionPTRValue == "global"
            ? "api.cognitive.microsoft.com"
            : "\(regionPTRValue).api.cognitive.microsoft.com"
        guard var componentsPTRValue = URLComponents(string: "https://\(hostPTRValue)/vision/v3.2/ocr") else {
            throw OCRPTRError.networkPTR
        }
        componentsPTRValue.queryItems = [
            URLQueryItem(name: "language", value: "unk"),
            URLQueryItem(name: "detectOrientation", value: "true")
        ]
        guard let urlPTRValue = componentsPTRValue.url else { throw OCRPTRError.networkPTR }
        var requestPTRValue = URLRequest(url: urlPTRValue)
        requestPTRValue.httpMethod = "POST"
        requestPTRValue.timeoutInterval = 10
        requestPTRValue.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        requestPTRValue.setValue(configurationPTRValue.microsoftPTRAPIKey, forHTTPHeaderField: "Ocp-Apim-Subscription-Key")
        requestPTRValue.httpBody = dataPTRValue
        let (responseDataPTRValue, responsePTRValue) = try await sessionPTRValue.data(for: requestPTRValue)
        guard let httpPTRValue = responsePTRValue as? HTTPURLResponse else { throw OCRPTRError.networkPTR }
        if httpPTRValue.statusCode == 401 || httpPTRValue.statusCode == 403 { throw OCRPTRError.unauthorizedPTR }
        if httpPTRValue.statusCode == 429 { throw OCRPTRError.quotaPTR }
        guard httpPTRValue.statusCode == 200 else { throw OCRPTRError.serverPTR }
        guard let jsonPTRValue = try? JSONSerialization.jsonObject(with: responseDataPTRValue) as? [String: Any],
              let regionsPTRValue = jsonPTRValue["regions"] as? [[String: Any]] else {
            throw OCRPTRError.noResultPTR
        }
        var linesPTRValue: [String] = []
        for regionPTRValue in regionsPTRValue {
            guard let regionLinesPTRValue = regionPTRValue["lines"] as? [[String: Any]] else { continue }
            for linePTRValue in regionLinesPTRValue {
                guard let wordsPTRValue = linePTRValue["words"] as? [[String: Any]] else { continue }
                let lineTextPTRValue = wordsPTRValue.compactMap { $0["text"] as? String }.joined(separator: " ")
                if !lineTextPTRValue.isEmpty { linesPTRValue.append(lineTextPTRValue) }
            }
        }
        return linesPTRValue.joined(separator: "\n")
    }
}
