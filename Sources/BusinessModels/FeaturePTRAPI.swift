// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation

protocol FeaturePTRAPI: Sendable {
    func loadPTRSnapshot() async throws -> RecordsPTRSnapshot
    func applyPTREdit(_ commandPTRValue: RecordsPTRChange) async throws -> RecordsPTRSnapshot
}
