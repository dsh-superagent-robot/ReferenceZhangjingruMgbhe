// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation

struct RecordsPTRSnapshot: Codable, Equatable, Sendable {
    var recordPTRRevision: Int
    var storedPTRRecords: [RecordsPTRRecord]

    private enum CodingKeys: String, CodingKey {
        case recordPTRRevision = "revision"
        case storedPTRRecords = "records"
    }

    init(recordPTRRevision: Int = 0, storedPTRRecords: [RecordsPTRRecord] = []) {
        self.recordPTRRevision = recordPTRRevision
        self.storedPTRRecords = storedPTRRecords
    }
}
