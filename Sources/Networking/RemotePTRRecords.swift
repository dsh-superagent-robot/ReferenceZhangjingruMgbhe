// Architecture: PortsAndAdapters
// Layer: Data

import Foundation

/// 可注入的远端读取。仅在配置远端记录地址后使用。
struct RemotePTRRecords: Sendable {
    let sessionPTRValue: URLSession

    func fetchPTRRecords(fromPTRSource endpointPTRValue: URL) async throws -> [RecordsPTRRecord] {
        guard endpointPTRValue.scheme?.lowercased() == "https" else {
            throw URLError(.unsupportedURL)
        }
        let (bytesPTRValue, responsePTRValue) = try await sessionPTRValue.bytes(from: endpointPTRValue)
        guard let httpPTRValue = responsePTRValue as? HTTPURLResponse,
              httpPTRValue.statusCode == 200 else { throw URLError(.badServerResponse) }
        var dataPTRValue = Data()
        for try await bytePTRValue in bytesPTRValue {
            guard dataPTRValue.count < 2 * 1_024 * 1_024 else {
                throw URLError(.dataLengthExceedsMaximum)
            }
            dataPTRValue.append(bytePTRValue)
        }
        let decoderPTRValue = JSONDecoder()
        decoderPTRValue.dateDecodingStrategy = .iso8601
        let storedPTRRecords = try decoderPTRValue.decode([RecordsPTRRecord].self, from: dataPTRValue)
        try EditPTRRules.validatePTRSnapshot(
            RecordsPTRSnapshot(recordPTRRevision: 0, storedPTRRecords: storedPTRRecords)
        )
        return storedPTRRecords
    }
}
