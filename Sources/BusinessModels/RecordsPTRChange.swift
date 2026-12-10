// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation

enum RecordsPTRChange: Codable, Equatable, Sendable {
    case savePTRRecord(RecordsPTRRecord)
    case deletePTRRecord(UUID)
    case deletePTRAllRecords
    case clearPTRHistoryKeepingFavorites

    private enum CodingKeys: String, CodingKey {
        case savePTRRecord = "save"
        case deletePTRRecord = "delete"
        case deletePTRAllRecords = "deleteAll"
        case clearPTRHistoryKeepingFavorites = "clearHistory"
    }

    private enum SaveCodingKeys: String, CodingKey {
        case record
    }

    init(from decoder: any Decoder) throws {
        let containerPTRValue = try decoder.container(keyedBy: CodingKeys.self)
        if containerPTRValue.contains(.savePTRRecord) {
            let savePTRValue = try containerPTRValue.nestedContainer(
                keyedBy: SaveCodingKeys.self, forKey: .savePTRRecord
            )
            self = .savePTRRecord(try savePTRValue.decode(RecordsPTRRecord.self, forKey: .record))
        } else if containerPTRValue.contains(.deletePTRRecord) {
            self = .deletePTRRecord(try containerPTRValue.decode(UUID.self, forKey: .deletePTRRecord))
        } else if containerPTRValue.contains(.clearPTRHistoryKeepingFavorites) {
            self = .clearPTRHistoryKeepingFavorites
        } else {
            self = .deletePTRAllRecords
        }
    }

    func encode(to encoder: any Encoder) throws {
        var containerPTRValue = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .savePTRRecord(let recordPTRValue):
            var savePTRValue = containerPTRValue.nestedContainer(
                keyedBy: SaveCodingKeys.self, forKey: .savePTRRecord
            )
            try savePTRValue.encode(recordPTRValue, forKey: .record)
        case .deletePTRRecord(let recordPTRIdentifier):
            try containerPTRValue.encode(recordPTRIdentifier, forKey: .deletePTRRecord)
        case .deletePTRAllRecords:
            try containerPTRValue.encode(true, forKey: .deletePTRAllRecords)
        case .clearPTRHistoryKeepingFavorites:
            try containerPTRValue.encode(true, forKey: .clearPTRHistoryKeepingFavorites)
        }
    }
}
