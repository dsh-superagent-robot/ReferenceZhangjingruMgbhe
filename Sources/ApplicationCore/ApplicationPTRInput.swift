// Architecture: PortsAndAdapters
// Layer: Application

import Foundation

protocol ApplicationPTRInput: Sendable {
    func listPTRRecords() async throws -> RecordsPTRSnapshot
    func submitPTRChange(_ applyPTREdit: RecordsPTRChange) async throws -> RecordsPTRSnapshot
}
