// Architecture: PortsAndAdapters
// Layer: Composition Root

import Foundation

enum RecordsPTRAssembly {
    static func makePTRFeature(filePTRURL: URL) throws -> RecordsPTRFeature {
        try makePTRFeature(dataPTRRepository: FilePTRStorage(filePTRURL: filePTRURL))
    }

    static func makePTRFeature(dataPTRRepository: any RecordsPTRRepository) throws -> RecordsPTRFeature {
        RecordsPTRFeature(applicationPTRInput: RecordPTRApplication(filePTRStorage: dataPTRRepository))
    }

    static func defaultRecordsFileURL() throws -> URL {
        let supportPTRValue = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let identityPTRValue = Bundle.main.bundleIdentifier ?? "com.translation.offline.mist"
        let folderPTRValue = supportPTRValue.appendingPathComponent(identityPTRValue, isDirectory: true)
        try FileManager.default.createDirectory(at: folderPTRValue, withIntermediateDirectories: true)
        return folderPTRValue.appendingPathComponent("plan-j-records.json")
    }
}
