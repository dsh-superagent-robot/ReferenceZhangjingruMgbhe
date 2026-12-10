// Architecture: PortsAndAdapters
// Layer: Application

import Foundation
import Combine

@MainActor
final class RecordsPTRStore: ObservableObject {
    @Published private(set) var snapshotPTRValue = RecordsPTRSnapshot()
    @Published private(set) var isPTRBusy = false
    @Published var noticePTRValue: String?

    let featurePTRValue: RecordsPTRFeature

    init(featurePTRValue: RecordsPTRFeature) {
        self.featurePTRValue = featurePTRValue
    }

    var sortedPTRRecords: [RecordsPTRRecord] {
        EditPTRRules.sortedPTRRecords(snapshotPTRValue.storedPTRRecords)
    }

    var historyPTRRecords: [RecordsPTRRecord] {
        sortedPTRRecords
    }

    var favoritePTRRecords: [RecordsPTRRecord] {
        sortedPTRRecords.filter(\.recordPTRIsFavorite)
    }

    func loadPTRRecords() async {
        guard !isPTRBusy else { return }
        isPTRBusy = true
        defer { isPTRBusy = false }
        do {
            snapshotPTRValue = try await featurePTRValue.loadPTRSnapshot()
        } catch {
            noticePTRValue = error.localizedDescription
        }
    }

    @discardableResult
    func applyPTRChange(_ changePTRValue: RecordsPTRChange) async -> Bool {
        guard !isPTRBusy else {
            noticePTRValue = AppPTRError.operationPTRBusy.localizedDescription
            return false
        }
        isPTRBusy = true
        defer { isPTRBusy = false }
        do {
            snapshotPTRValue = try await featurePTRValue.applyPTREdit(changePTRValue)
            return true
        } catch {
            noticePTRValue = error.localizedDescription
            return false
        }
    }

    @discardableResult
    func savePTRTranslation(
        sourcePTRText: String,
        targetPTRText: String,
        sourcePTRLanguage: String,
        targetPTRLanguage: String,
        transliterationPTRValue: String = "",
        meaningPTRValue: String = "",
        sourcePTRKind: String = "text",
        enginePTRName: String = ""
    ) async -> RecordsPTRRecord? {
        guard !isPTRBusy else {
            noticePTRValue = AppPTRError.operationPTRBusy.localizedDescription
            return nil
        }
        isPTRBusy = true
        defer { isPTRBusy = false }
        let nowPTRValue = Date()
        let recordPTRValue = RecordsPTRRecord(
            recordPTRSourceText: sourcePTRText,
            recordPTRTargetText: targetPTRText,
            recordPTRSourceLanguage: sourcePTRLanguage,
            recordPTRTargetLanguage: targetPTRLanguage,
            recordPTRTransliteration: transliterationPTRValue,
            recordPTRMeaning: meaningPTRValue,
            recordPTRSourceKind: sourcePTRKind,
            recordPTRIsFavorite: false,
            recordPTRDateCreated: nowPTRValue,
            recordPTRDateUpdated: nowPTRValue,
            recordPTREngineName: enginePTRName
        )
        do {
            snapshotPTRValue = try await featurePTRValue.applyPTREdit(.savePTRRecord(recordPTRValue))
            return recordPTRValue
        } catch {
            noticePTRValue = error.localizedDescription
            return nil
        }
    }

    func recordPTR(forPTRIdentifier identifierPTRValue: UUID) -> RecordsPTRRecord? {
        snapshotPTRValue.storedPTRRecords.first { $0.id == identifierPTRValue }
    }

    func favoritePTRRecord(_ recordPTRValue: RecordsPTRRecord) async -> Bool {
        var updatedPTRValue = recordPTRValue
        updatedPTRValue.recordPTRIsFavorite.toggle()
        updatedPTRValue.recordPTRDateUpdated = Date()
        return await applyPTRChange(.savePTRRecord(updatedPTRValue))
    }

    func deletePTRRecord(_ recordPTRValue: RecordsPTRRecord) async -> Bool {
        await applyPTRChange(.deletePTRRecord(recordPTRValue.id))
    }

    func deletePTRRecords(_ recordsPTRValue: [RecordsPTRRecord]) async -> Bool {
        guard !recordsPTRValue.isEmpty else { return true }
        for recordPTRValue in recordsPTRValue {
            let succeededPTRValue = await applyPTRChange(.deletePTRRecord(recordPTRValue.id))
            if !succeededPTRValue { return false }
        }
        return true
    }

    func clearPTRHistory() async -> Bool {
        await applyPTRChange(.clearPTRHistoryKeepingFavorites)
    }

    func deletePTRAll() async -> Bool {
        await applyPTRChange(.deletePTRAllRecords)
    }
}
