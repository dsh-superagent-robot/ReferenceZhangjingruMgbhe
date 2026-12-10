// Architecture: PortsAndAdapters
// Layer: Test

import XCTest
@testable import ReferenceZhangjingruMgbhe

final class RecordsPTRRulesTests: XCTestCase {
    private func makePTRRecord(
        _ sourcePTRValue: String = "你好",
        targetPTRValue: String = "Hello",
        favoritePTRValue: Bool = false
    ) -> RecordsPTRRecord {
        RecordsPTRRecord(
            recordPTRSourceText: sourcePTRValue,
            recordPTRTargetText: targetPTRValue,
            recordPTRSourceLanguage: "zh-Hans",
            recordPTRTargetLanguage: "en",
            recordPTRIsFavorite: favoritePTRValue
        )
    }

    func testPTRSaveTrimsAndAppends() throws {
        let recordPTRValue = makePTRRecord("  你好  ")
        let snapshotPTRValue = try EditPTRRules.applyPTRChange(
            .savePTRRecord(recordPTRValue),
            toPTRTarget: RecordsPTRSnapshot()
        )
        XCTAssertEqual(snapshotPTRValue.storedPTRRecords.count, 1)
        XCTAssertEqual(snapshotPTRValue.storedPTRRecords.first?.recordPTRSourceText, "你好")
    }

    func testPTRSaveRejectsEmptySource() {
        let recordPTRValue = makePTRRecord("   ")
        XCTAssertThrowsError(
            try EditPTRRules.applyPTRChange(.savePTRRecord(recordPTRValue), toPTRTarget: RecordsPTRSnapshot())
        ) { errorPTRValue in
            XCTAssertEqual(errorPTRValue as? AppPTRError, .emptyPTRTitle)
        }
    }

    func testPTRDeleteMissingThrows() {
        let snapshotPTRValue = RecordsPTRSnapshot(recordPTRRevision: 0, storedPTRRecords: [makePTRRecord()])
        XCTAssertThrowsError(
            try EditPTRRules.applyPTRChange(.deletePTRRecord(UUID()), toPTRTarget: snapshotPTRValue)
        ) { errorPTRValue in
            XCTAssertEqual(errorPTRValue as? AppPTRError, .notPTRFound)
        }
    }

    func testPTRClearHistoryKeepsFavorites() throws {
        let snapshotPTRValue = RecordsPTRSnapshot(
            recordPTRRevision: 2,
            storedPTRRecords: [makePTRRecord(favoritePTRValue: true), makePTRRecord("再见", targetPTRValue: "Goodbye")]
        )
        let resultPTRValue = try EditPTRRules.applyPTRChange(
            .clearPTRHistoryKeepingFavorites,
            toPTRTarget: snapshotPTRValue
        )
        XCTAssertEqual(resultPTRValue.storedPTRRecords.count, 1)
        XCTAssertTrue(resultPTRValue.storedPTRRecords[0].recordPTRIsFavorite)
    }

    func testPTRFileStorageRoundTripAndConflict() async throws {
        let folderPTRValue = FileManager.default.temporaryDirectory
            .appendingPathComponent("ptr-tests-\(UUID().uuidString)", isDirectory: true)
        let urlPTRValue = folderPTRValue.appendingPathComponent("records.json")
        defer { try? FileManager.default.removeItem(at: folderPTRValue) }

        let firstPTRStorage = FilePTRStorage(filePTRURL: urlPTRValue)
        let emptyPTRValue = try await firstPTRStorage.loadPTRSnapshot()
        XCTAssertEqual(emptyPTRValue.recordPTRRevision, 0)

        let candidatePTRValue = RecordsPTRSnapshot(recordPTRRevision: 0, storedPTRRecords: [makePTRRecord()])
        let savedPTRValue = try await firstPTRStorage.commitPTRChange(candidatePTRValue, expectedPTRRevision: 0)
        XCTAssertEqual(savedPTRValue.recordPTRRevision, 1)

        let secondPTRStorage = FilePTRStorage(filePTRURL: urlPTRValue)
        let loadedPTRValue = try await secondPTRStorage.loadPTRSnapshot()
        XCTAssertEqual(loadedPTRValue.storedPTRRecords.count, 1)

        let stalePTRValue = RecordsPTRSnapshot(recordPTRRevision: 0, storedPTRRecords: [])
        do {
            _ = try await secondPTRStorage.commitPTRChange(stalePTRValue, expectedPTRRevision: 0)
            XCTFail("expected conflict")
        } catch {
            XCTAssertEqual(error as? AppPTRError, .conflictPTRValue)
        }
    }

    func testPTRLocalEngineTranslatesSupportedPhrase() throws {
        let enginePTRValue = LocalPTREngine(
            lexiconPTRValue: OfflinePTRLexicon(
                phrasesPTRValue: [
                    OfflinePTRLexicon.EntryPTRValue(
                        sourcePTRValue: "你好",
                        sourcePTRLanguage: "zh-Hans",
                        targetPTRLanguage: "en",
                        targetPTRValue: "Hello"
                    )
                ],
                wordsPTRValue: []
            )
        )
        XCTAssertEqual(
            try enginePTRValue.translatePTRValue("你好", fromPTRLanguage: "zh-Hans", toPTRLanguage: "en"),
            "Hello"
        )
    }

    func testPTRPDFExporterCreatesPDF() throws {
        let recordPTRValue = RecordsPTRRecord(
            recordPTRSourceText: "你好",
            recordPTRTargetText: "Hello",
            recordPTRSourceLanguage: "zh-Hans",
            recordPTRTargetLanguage: "en"
        )
        let urlPTRValue = PDFPTRExporter.makePTRPDF(
            groupsPTRValue: [
                PDFPTRExporter.GroupPTRValue(titlePTRValue: "简体中文 → 英语", recordsPTRValue: [recordPTRValue])
            ],
            filePTRName: "ptr-unit-test"
        )
        let unwrappedPTRURL = try XCTUnwrap(urlPTRValue)
        defer { try? FileManager.default.removeItem(at: unwrappedPTRURL) }
        let dataPTRValue = try Data(contentsOf: unwrappedPTRURL)
        XCTAssertGreaterThan(dataPTRValue.count, 500)
        XCTAssertEqual(String(data: dataPTRValue.prefix(4), encoding: .utf8), "%PDF")
    }
}
