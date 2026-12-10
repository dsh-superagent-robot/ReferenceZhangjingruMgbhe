// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation

enum EditPTRRules {
    static func validatePTRSnapshot(_ currentPTRSnapshot: RecordsPTRSnapshot) throws {
        guard currentPTRSnapshot.recordPTRRevision >= 0 else { throw AppPTRError.corruptPTRData }
        guard Set(currentPTRSnapshot.storedPTRRecords.map(\.id)).count == currentPTRSnapshot.storedPTRRecords.count else {
            throw AppPTRError.duplicatePTRID
        }
        guard currentPTRSnapshot.storedPTRRecords.allSatisfy({
            !$0.recordPTRSourceText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && !$0.recordPTRTargetText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && !$0.recordPTRSourceLanguage.isEmpty
                && !$0.recordPTRTargetLanguage.isEmpty
        }) else { throw AppPTRError.corruptPTRData }
    }

    static func applyPTRChange(
        _ applyPTREdit: RecordsPTRChange,
        toPTRTarget inputPTRSource: RecordsPTRSnapshot
    ) throws -> RecordsPTRSnapshot {
        try validatePTRSnapshot(inputPTRSource)
        var nextPTRValue = inputPTRSource
        switch applyPTREdit {
        case .savePTRRecord(var currentPTRRecord):
            currentPTRRecord.recordPTRSourceText = currentPTRRecord.recordPTRSourceText
                .trimmingCharacters(in: .whitespacesAndNewlines)
            currentPTRRecord.recordPTRTargetText = currentPTRRecord.recordPTRTargetText
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !currentPTRRecord.recordPTRSourceText.isEmpty else { throw AppPTRError.emptyPTRTitle }
            guard !currentPTRRecord.recordPTRTargetText.isEmpty else { throw AppPTRError.emptyPTRTranslation }
            guard !currentPTRRecord.recordPTRSourceLanguage.isEmpty,
                  !currentPTRRecord.recordPTRTargetLanguage.isEmpty else {
                throw AppPTRError.unsupportedPTRLanguage
            }
            if let indexPTRValue = nextPTRValue.storedPTRRecords.firstIndex(where: { $0.id == currentPTRRecord.id }) {
                nextPTRValue.storedPTRRecords[indexPTRValue] = currentPTRRecord
            } else {
                nextPTRValue.storedPTRRecords.append(currentPTRRecord)
            }
        case .deletePTRRecord(let recordPTRIdentifier):
            guard nextPTRValue.storedPTRRecords.contains(where: { $0.id == recordPTRIdentifier }) else {
                throw AppPTRError.notPTRFound
            }
            nextPTRValue.storedPTRRecords.removeAll { $0.id == recordPTRIdentifier }
        case .deletePTRAllRecords:
            nextPTRValue.storedPTRRecords.removeAll()
        case .clearPTRHistoryKeepingFavorites:
            nextPTRValue.storedPTRRecords.removeAll { !$0.recordPTRIsFavorite }
        }
        return nextPTRValue
    }

    static func sortedPTRRecords(_ inputPTRRecords: [RecordsPTRRecord]) -> [RecordsPTRRecord] {
        inputPTRRecords.sorted { lhsPTRValue, rhsPTRValue in
            if lhsPTRValue.recordPTRDateCreated == rhsPTRValue.recordPTRDateCreated {
                return lhsPTRValue.id.uuidString < rhsPTRValue.id.uuidString
            }
            return lhsPTRValue.recordPTRDateCreated > rhsPTRValue.recordPTRDateCreated
        }
    }

    static func matchesPTRSearch(_ recordPTRValue: RecordsPTRRecord, queryPTRValue: String) -> Bool {
        let trimmedPTRQuery = queryPTRValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPTRQuery.isEmpty else { return true }
        return recordPTRValue.recordPTRSourceText.localizedCaseInsensitiveContains(trimmedPTRQuery)
            || recordPTRValue.recordPTRTargetText.localizedCaseInsensitiveContains(trimmedPTRQuery)
    }
}
