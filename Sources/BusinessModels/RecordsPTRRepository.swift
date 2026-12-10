// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation

protocol RecordsPTRRepository: Sendable {
    func loadPTRSnapshot() async throws -> RecordsPTRSnapshot
    func commitPTRChange(_ candidatePTRValue: RecordsPTRSnapshot, expectedPTRRevision recordPTRRevision: Int) async throws -> RecordsPTRSnapshot
}
