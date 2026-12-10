// Architecture: PortsAndAdapters
// Layer: Data

import Foundation

/// Google Cloud Translation / Microsoft Translator 的云端适配器。凭据由使用者在设置中提供。
struct CloudPTRTranslation: Sendable {
    let sessionPTRValue: URLSession

    init(sessionPTRValue: URLSession? = nil) {
        if let sessionPTRValue {
            self.sessionPTRValue = sessionPTRValue
        } else {
            let configurationPTRValue = URLSessionConfiguration.ephemeral
            configurationPTRValue.timeoutIntervalForRequest = 30
            configurationPTRValue.timeoutIntervalForResource = 60
            self.sessionPTRValue = URLSession(configuration: configurationPTRValue)
        }
    }

    func translatePTRValue(
        _ textPTRValue: String,
        sourcePTRLanguage: LanguagePTRValue,
        targetPTRLanguage: LanguagePTRValue,
        configurationPTRValue: ServicePTRConfiguration
    ) async throws -> String {
        if configurationPTRValue.hasPTRGoogleCredential {
            return try await googlePTRTranslate(
                textPTRValue,
                sourcePTRValue: sourcePTRLanguage,
                targetPTRValue: targetPTRLanguage,
                keyPTRValue: configurationPTRValue.googlePTRAPIKey
            )
        }
        if configurationPTRValue.hasPTRMicrosoftCredential {
            return try await microsoftPTRTranslate(
                textPTRValue,
                sourcePTRValue: sourcePTRLanguage,
                targetPTRValue: targetPTRLanguage,
                configurationPTRValue: configurationPTRValue
            )
        }
        throw AppPTRError.missingPTRCredential
    }

    private func googlePTRTranslate(
        _ textPTRValue: String,
        sourcePTRValue: LanguagePTRValue,
        targetPTRValue: LanguagePTRValue,
        keyPTRValue: String
    ) async throws -> String {
        guard var componentsPTRValue = URLComponents(string: "https://translation.googleapis.com/language/translate/v2") else {
            throw AppPTRError.invalidPTRInput
        }
        componentsPTRValue.queryItems = [URLQueryItem(name: "key", value: keyPTRValue)]
        guard let urlPTRValue = componentsPTRValue.url else { throw AppPTRError.invalidPTRInput }
        var requestPTRValue = URLRequest(url: urlPTRValue)
        requestPTRValue.httpMethod = "POST"
        requestPTRValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let bodyPTRValue: [String: Any] = [
            "q": [textPTRValue],
            "source": sourcePTRValue.codePTRGoogle,
            "target": targetPTRValue.codePTRGoogle,
            "format": "text"
        ]
        requestPTRValue.httpBody = try JSONSerialization.data(withJSONObject: bodyPTRValue)
        let (dataPTRValue, responsePTRValue) = try await sessionPTRValue.data(for: requestPTRValue)
        guard let httpPTRValue = responsePTRValue as? HTTPURLResponse else {
            throw AppPTRError.translationPTRNetwork
        }
        guard httpPTRValue.statusCode == 200 else {
            throw AppPTRError.translationPTRNetwork
        }
        guard let jsonPTRValue = try? JSONSerialization.jsonObject(with: dataPTRValue) as? [String: Any],
              let dataObjectPTRValue = jsonPTRValue["data"] as? [String: Any],
              let translationsPTRValue = dataObjectPTRValue["translations"] as? [[String: Any]],
              let translatedPTRValue = translationsPTRValue.first?["translatedText"] as? String else {
            throw AppPTRError.emptyPTRTranslation
        }
        return Self.decodePTRHTMLEntities(translatedPTRValue)
    }

    private func microsoftPTRTranslate(
        _ textPTRValue: String,
        sourcePTRValue: LanguagePTRValue,
        targetPTRValue: LanguagePTRValue,
        configurationPTRValue: ServicePTRConfiguration
    ) async throws -> String {
        guard var componentsPTRValue = URLComponents(string: "https://api.cognitive.microsofttranslator.com/translate") else {
            throw AppPTRError.invalidPTRInput
        }
        componentsPTRValue.queryItems = [
            URLQueryItem(name: "api-version", value: "3.0"),
            URLQueryItem(name: "from", value: sourcePTRValue.codePTRMicrosoft),
            URLQueryItem(name: "to", value: targetPTRValue.codePTRMicrosoft)
        ]
        guard let urlPTRValue = componentsPTRValue.url else { throw AppPTRError.invalidPTRInput }
        var requestPTRValue = URLRequest(url: urlPTRValue)
        requestPTRValue.httpMethod = "POST"
        requestPTRValue.setValue("application/json", forHTTPHeaderField: "Content-Type")
        requestPTRValue.setValue(configurationPTRValue.microsoftPTRAPIKey, forHTTPHeaderField: "Ocp-Apim-Subscription-Key")
        if !configurationPTRValue.microsoftPTRRegion.isEmpty,
           configurationPTRValue.microsoftPTRRegion != "global" {
            requestPTRValue.setValue(configurationPTRValue.microsoftPTRRegion, forHTTPHeaderField: "Ocp-Apim-Subscription-Region")
        }
        requestPTRValue.httpBody = try JSONSerialization.data(withJSONObject: [["Text": textPTRValue]])
        let (dataPTRValue, responsePTRValue) = try await sessionPTRValue.data(for: requestPTRValue)
        guard let httpPTRValue = responsePTRValue as? HTTPURLResponse, httpPTRValue.statusCode == 200 else {
            throw AppPTRError.translationPTRNetwork
        }
        guard let jsonPTRValue = try JSONSerialization.jsonObject(with: dataPTRValue) as? [[String: Any]],
              let translationsPTRValue = jsonPTRValue.first?["translations"] as? [[String: Any]],
              let translatedPTRValue = translationsPTRValue.first?["text"] as? String else {
            throw AppPTRError.emptyPTRTranslation
        }
        return translatedPTRValue
    }

    static func decodePTRHTMLEntities(_ textPTRValue: String) -> String {
        textPTRValue
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&#x27;", with: "'")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&nbsp;", with: " ")
    }
}
