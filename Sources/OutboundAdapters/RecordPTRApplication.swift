// Architecture: PortsAndAdapters
// Layer: OutboundAdapters

import Foundation

struct RecordPTRApplication: ApplicationPTRInput {
    let filePTRStorage: any RecordsPTRRepository

    func listPTRRecords() async throws -> RecordsPTRSnapshot {
        try await filePTRStorage.loadPTRSnapshot()
    }

    func submitPTRChange(_ applyPTREdit: RecordsPTRChange) async throws -> RecordsPTRSnapshot {
        try await CommitPTROperation.runPTROperation(filePTRStorage, applyPTREdit)
    }
}
