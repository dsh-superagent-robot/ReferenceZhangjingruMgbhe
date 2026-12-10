// Architecture: PortsAndAdapters
// Layer: Data

import Foundation
import Security

struct KeychainPTRStore: Sendable {
    static let sharedPTRValue = KeychainPTRStore(servicePTRValue: "com.translation.offline.mist.keys")

    let servicePTRValue: String

    func readPTRValue(forPTRKey keyPTRValue: String) -> String {
        let queryPTRValue: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicePTRValue,
            kSecAttrAccount as String: keyPTRValue,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var resultPTRValue: CFTypeRef?
        guard SecItemCopyMatching(queryPTRValue as CFDictionary, &resultPTRValue) == errSecSuccess,
              let dataPTRValue = resultPTRValue as? Data,
              let textPTRValue = String(data: dataPTRValue, encoding: .utf8) else {
            return ""
        }
        return textPTRValue
    }

    func writePTRValue(_ valuePTRValue: String, forPTRKey keyPTRValue: String) {
        let queryPTRValue: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: servicePTRValue,
            kSecAttrAccount as String: keyPTRValue
        ]
        let dataPTRValue = Data(valuePTRValue.utf8)
        let statusPTRValue = SecItemCopyMatching(queryPTRValue as CFDictionary, nil)
        if statusPTRValue == errSecSuccess {
            let attributesPTRValue: [String: Any] = [kSecValueData as String: dataPTRValue]
            SecItemUpdate(queryPTRValue as CFDictionary, attributesPTRValue as CFDictionary)
        } else if !valuePTRValue.isEmpty {
            var newPTRValue = queryPTRValue
            newPTRValue[kSecValueData as String] = dataPTRValue
            newPTRValue[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            SecItemAdd(newPTRValue as CFDictionary, nil)
        }
    }
}

struct ServicePTRConfiguration: Equatable, Sendable {
    var googlePTRAPIKey: String = ""
    var microsoftPTRAPIKey: String = ""
    var microsoftPTRRegion: String = "global"
    var aiPTREndpoint: String = ""
    var aiPTRAPIKey: String = ""
    var aiPTRModel: String = "gpt-4o-mini"
    var ocrPTRProvider: String = "vision"
    var newsPTREndpoint: String = ""
    var newsPTRAPIKey: String = ""
    var preferPTRCloudTranslation: Bool = false

    var hasPTRGoogleCredential: Bool { !googlePTRAPIKey.isEmpty }
    var hasPTRMicrosoftCredential: Bool { !microsoftPTRAPIKey.isEmpty }
    var hasPTRAICredential: Bool { !aiPTREndpoint.isEmpty && !aiPTRAPIKey.isEmpty }
    var hasPTRNewsCredential: Bool { !newsPTREndpoint.isEmpty }
}
