// Architecture: PortsAndAdapters
// Layer: OutboundAdapters

import Foundation

struct RecordsPTRFeature: FeaturePTRAPI {
    let applicationPTRInput: any ApplicationPTRInput

    func loadPTRSnapshot() async throws -> RecordsPTRSnapshot {
        try await applicationPTRInput.listPTRRecords()
    }

    func applyPTREdit(_ commandPTRValue: RecordsPTRChange) async throws -> RecordsPTRSnapshot {
        try await applicationPTRInput.submitPTRChange(commandPTRValue)
    }
}
