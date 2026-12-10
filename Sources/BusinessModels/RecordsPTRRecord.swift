// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation

/// 一条翻译记录。历史与收藏是同一张表的两种筛选（isFavorite）。
struct RecordsPTRRecord: Codable, Equatable, Identifiable, Hashable, Sendable {
    let id: UUID
    var recordPTRSourceText: String
    var recordPTRTargetText: String
    var recordPTRSourceLanguage: String
    var recordPTRTargetLanguage: String
    var recordPTRTransliteration: String
    var recordPTRMeaning: String
    var recordPTRSourceKind: String
    var recordPTRIsFavorite: Bool
    var recordPTRDateCreated: Date
    var recordPTRDateUpdated: Date
    var recordPTREngineName: String

    private enum CodingKeys: String, CodingKey {
        case id
        case recordPTRSourceText = "sourceText"
        case recordPTRTargetText = "targetText"
        case recordPTRSourceLanguage = "sourceLanguage"
        case recordPTRTargetLanguage = "targetLanguage"
        case recordPTRTransliteration = "transliteration"
        case recordPTRMeaning = "meaning"
        case recordPTRSourceKind = "sourceKind"
        case recordPTRIsFavorite = "isFavorite"
        case recordPTRDateCreated = "dateCreate"
        case recordPTRDateUpdated = "dateUpdate"
        case recordPTREngineName = "engineName"
    }

    init(
        id: UUID = UUID(),
        recordPTRSourceText: String,
        recordPTRTargetText: String,
        recordPTRSourceLanguage: String,
        recordPTRTargetLanguage: String,
        recordPTRTransliteration: String = "",
        recordPTRMeaning: String = "",
        recordPTRSourceKind: String = "text",
        recordPTRIsFavorite: Bool = false,
        recordPTRDateCreated: Date = Date(),
        recordPTRDateUpdated: Date = Date(),
        recordPTREngineName: String = ""
    ) {
        self.id = id
        self.recordPTRSourceText = recordPTRSourceText
        self.recordPTRTargetText = recordPTRTargetText
        self.recordPTRSourceLanguage = recordPTRSourceLanguage
        self.recordPTRTargetLanguage = recordPTRTargetLanguage
        self.recordPTRTransliteration = recordPTRTransliteration
        self.recordPTRMeaning = recordPTRMeaning
        self.recordPTRSourceKind = recordPTRSourceKind
        self.recordPTRIsFavorite = recordPTRIsFavorite
        self.recordPTRDateCreated = recordPTRDateCreated
        self.recordPTRDateUpdated = recordPTRDateUpdated
        self.recordPTREngineName = recordPTREngineName
    }
}
