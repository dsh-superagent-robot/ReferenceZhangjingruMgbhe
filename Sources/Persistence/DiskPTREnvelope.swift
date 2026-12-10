// Architecture: PortsAndAdapters
// Layer: Data

import Foundation

struct DiskPTREnvelope: Codable, Sendable {
    let schemaPTRVersion: Int
    let currentPTRSnapshot: RecordsPTRSnapshot

    private enum CodingKeys: String, CodingKey {
        case schemaPTRVersion = "schemaVersion"
        case currentPTRSnapshot = "snapshot"
    }
}
