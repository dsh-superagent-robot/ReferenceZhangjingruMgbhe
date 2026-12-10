// Architecture: PortsAndAdapters
// Layer: Application

import Foundation

/// 快捷录入入口：Siri / 深链等非编辑界面复用同一应用服务。
struct QuickPTREntry: Sendable {
    let applicationPTRInput: any ApplicationPTRInput

    func submitPTRTranslation(
        _ recordPTRSourceText: String,
        targetPTRText: String,
        sourcePTRLanguage: String,
        targetPTRLanguage: String,
        sourcePTRKind: String = "text"
    ) async throws -> RecordsPTRSnapshot {
        let currentPTRRecord = RecordsPTRRecord(
            recordPTRSourceText: recordPTRSourceText,
            recordPTRTargetText: targetPTRText,
            recordPTRSourceLanguage: sourcePTRLanguage,
            recordPTRTargetLanguage: targetPTRLanguage,
            recordPTRSourceKind: sourcePTRKind,
            recordPTREngineName: "快捷录入"
        )
        return try await applicationPTRInput.submitPTRChange(.savePTRRecord(currentPTRRecord))
    }
}
