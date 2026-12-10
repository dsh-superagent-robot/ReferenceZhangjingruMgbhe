// Architecture: PortsAndAdapters
// Layer: Application

import Foundation

enum CommitPTROperation {
    static func runPTROperation(
        _ dataPTRRepository: any RecordsPTRRepository,
        _ applyPTREdit: RecordsPTRChange
    ) async throws -> RecordsPTRSnapshot {
        let inputPTRSource = try await dataPTRRepository.loadPTRSnapshot()
        let candidatePTRValue = try EditPTRRules.applyPTRChange(applyPTREdit, toPTRTarget: inputPTRSource)
        return try await dataPTRRepository.commitPTRChange(
            candidatePTRValue,
            expectedPTRRevision: inputPTRSource.recordPTRRevision
        )
    }
}
