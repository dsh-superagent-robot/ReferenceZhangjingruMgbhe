// Architecture: PortsAndAdapters
// Layer: Data

import Foundation

/// 带版本的原子文件存储。提交前校验已读版本，落盘成功后才更新内存缓存。
actor FilePTRStorage: RecordsPTRRepository {
    private let filePTRURL: URL
    private var cachedPTRValue: RecordsPTRSnapshot?

    private var encoderPTRValue: JSONEncoder {
        let encoderPTRNew = JSONEncoder()
        encoderPTRNew.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoderPTRNew.dateEncodingStrategy = .iso8601
        return encoderPTRNew
    }

    private var decoderPTRValue: JSONDecoder {
        let decoderPTRNew = JSONDecoder()
        decoderPTRNew.dateDecodingStrategy = .iso8601
        return decoderPTRNew
    }

    init(filePTRURL: URL) {
        self.filePTRURL = filePTRURL
    }

    func loadPTRSnapshot() throws -> RecordsPTRSnapshot {
        if let cachedPTRValue { return cachedPTRValue }
        guard FileManager.default.fileExists(atPath: filePTRURL.path) else {
            let emptyPTRValue = RecordsPTRSnapshot()
            cachedPTRValue = emptyPTRValue
            return emptyPTRValue
        }
        do {
            let dataPTRValue = try Data(contentsOf: filePTRURL)
            let envelopePTRValue = try decoderPTRValue.decode(DiskPTREnvelope.self, from: dataPTRValue)
            guard envelopePTRValue.schemaPTRVersion == 1 else { throw AppPTRError.corruptPTRData }
            try EditPTRRules.validatePTRSnapshot(envelopePTRValue.currentPTRSnapshot)
            cachedPTRValue = envelopePTRValue.currentPTRSnapshot
            return envelopePTRValue.currentPTRSnapshot
        } catch let errorPTRValue as AppPTRError {
            throw errorPTRValue
        } catch {
            throw AppPTRError.corruptPTRData
        }
    }

    func commitPTRChange(
        _ candidatePTRValue: RecordsPTRSnapshot,
        expectedPTRRevision recordPTRRevision: Int
    ) throws -> RecordsPTRSnapshot {
        let savedPTRValue = try loadPTRSnapshot()
        guard savedPTRValue.recordPTRRevision == recordPTRRevision,
              candidatePTRValue.recordPTRRevision == recordPTRRevision,
              recordPTRRevision < Int.max else {
            throw AppPTRError.conflictPTRValue
        }
        try EditPTRRules.validatePTRSnapshot(candidatePTRValue)
        var nextPTRValue = candidatePTRValue
        nextPTRValue.recordPTRRevision += 1
        let payloadPTRValue = try encoderPTRValue.encode(
            DiskPTREnvelope(schemaPTRVersion: 1, currentPTRSnapshot: nextPTRValue)
        )
        try FileManager.default.createDirectory(
            at: filePTRURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try payloadPTRValue.write(to: filePTRURL, options: .atomic)
        cachedPTRValue = nextPTRValue
        return nextPTRValue
    }
}
