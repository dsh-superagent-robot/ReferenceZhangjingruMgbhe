// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation

enum ChatPTRRole: String, Codable, Sendable {
    case userPTR
    case assistantPTR
}

struct ChatPTRMessage: Identifiable, Equatable, Sendable {
    let id: UUID
    var rolePTRValue: ChatPTRRole
    var textPTRValue: String
    var isPTRStreaming: Bool
    var isPTRError: Bool
    var feedbackPTRValue: Int?
    var followUpsPTRValue: [String]
    var isPTRCollapsed = false

    init(
        id: UUID = UUID(),
        rolePTRValue: ChatPTRRole,
        textPTRValue: String,
        isPTRStreaming: Bool = false,
        isPTRError: Bool = false,
        feedbackPTRValue: Int? = nil,
        followUpsPTRValue: [String] = []
    ) {
        self.id = id
        self.rolePTRValue = rolePTRValue
        self.textPTRValue = textPTRValue
        self.isPTRStreaming = isPTRStreaming
        self.isPTRError = isPTRError
        self.feedbackPTRValue = feedbackPTRValue
        self.followUpsPTRValue = followUpsPTRValue
    }
}

enum ChatPTRFollowUps {
    static let poolPTRValue: [String] = [
        "再举两个例句",
        "这句话用英语怎么说？",
        "还有更正式的说法吗？",
        "帮我解释一下其中的语法",
        "换成西班牙语怎么说？",
        "给我一个更口语的表达",
        "总结一下要点",
        "推荐相关的常用短语",
        "这个说法在商务场合合适吗？",
        "请用更简单的词表达"
    ]
}

struct AIWritingPTROption: Identifiable, Hashable, Sendable {
    enum KindPTR: String, Sendable {
        case keepOriginalPTR
        case fixGrammarPTR
        case friendlyPTR
        case professionalPTR
        case funnyPTR
        case flirtyPTR
        case simplifiedPTR
        case concisePTR
        case extendedPTR
    }

    let kindPTRValue: KindPTR
    var id: String { kindPTRValue.rawValue }

    var displayPTRName: String {
        switch kindPTRValue {
        case .keepOriginalPTR: "保持原样"
        case .fixGrammarPTR: "修正语法"
        case .friendlyPTR: "友好"
        case .professionalPTR: "正式"
        case .funnyPTR: "幽默"
        case .flirtyPTR: "亲昵"
        case .simplifiedPTR: "简洁"
        case .concisePTR: "缩短"
        case .extendedPTR: "扩写"
        }
    }

    static let allPTRValue: [AIWritingPTROption] = [
        .init(kindPTRValue: .keepOriginalPTR),
        .init(kindPTRValue: .fixGrammarPTR),
        .init(kindPTRValue: .friendlyPTR),
        .init(kindPTRValue: .professionalPTR),
        .init(kindPTRValue: .funnyPTR),
        .init(kindPTRValue: .flirtyPTR),
        .init(kindPTRValue: .simplifiedPTR),
        .init(kindPTRValue: .concisePTR),
        .init(kindPTRValue: .extendedPTR)
    ]
}

enum AIWritingPTRAction: String, Sendable {
    case proofreadPTR
    case replyPTR
    case rewritePTR
    case regeneratePTR
    case translatePTR

    var displayPTRName: String {
        switch self {
        case .proofreadPTR: "纠错"
        case .replyPTR: "回复"
        case .rewritePTR: "改写"
        case .regeneratePTR: "再生成"
        case .translatePTR: "翻译"
        }
    }
}

enum ContextualPTRCategory: String, CaseIterable, Identifiable, Sendable {
    case meaningPTR
    case dictionaryPTR
    case synonymsPTR
    case examplesPTR
    case tonePTR

    var id: String { rawValue }

    var displayPTRName: String {
        switch self {
        case .meaningPTR: "含义"
        case .dictionaryPTR: "词典"
        case .synonymsPTR: "同义词与反义词"
        case .examplesPTR: "例句"
        case .tonePTR: "语气"
        }
    }

    var defaultPTREnabled: Bool {
        switch self {
        case .examplesPTR, .synonymsPTR, .dictionaryPTR: true
        case .meaningPTR, .tonePTR: false
        }
    }
}

struct ContextualPTRRow: Identifiable, Sendable {
    let id = UUID()
    let titlePTRValue: String
    let valuePTRValue: String
}

struct ContextualPTRInfo: Identifiable, Sendable {
    let id = UUID()
    let categoryPTRValue: ContextualPTRCategory
    let rowsPTRValue: [ContextualPTRRow]
    var statePTRValue: String = "完成"
}

struct WritingPTRResult: Sendable {
    var textPTRValue: String
    var enginePTRName: String
}

struct AIComposedPTRPrompt: Sendable {
    var systemPTRValue: String
    var userPTRValue: String
}
