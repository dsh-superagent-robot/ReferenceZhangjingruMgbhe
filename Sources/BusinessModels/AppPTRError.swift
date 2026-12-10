// Architecture: PortsAndAdapters
// Layer: Domain

import Foundation

enum AppPTRError: Error, LocalizedError, Equatable {
    case emptyPTRTitle
    case duplicatePTRID
    case notPTRFound
    case conflictPTRValue
    case corruptPTRData
    case operationPTRBusy
    case emptyPTRTranslation
    case unsupportedPTRLanguage
    case translationPTRNetwork
    case translationPTRTimeout
    case missingPTRCredential
    case unsupportedPTRContent
    case permissionPTRDenied
    case mediaPTRUnavailable
    case quotaPTRExceeded
    case aiPTRUnavailable
    case storePTRUnavailable
    case invalidPTRInput
    case languagePTRNotDetected

    var errorDescription: String? {
        switch self {
        case .emptyPTRTitle: "请填写要翻译的内容"
        case .duplicatePTRID: "数据标识重复"
        case .notPTRFound: "记录已不存在"
        case .conflictPTRValue: "数据已更新，请刷新后重试"
        case .corruptPTRData: "无法读取保存的数据"
        case .operationPTRBusy: "操作进行中，请稍后重试"
        case .emptyPTRTranslation: "没有获得译文，请调整内容后重试"
        case .unsupportedPTRLanguage: "暂不支持该语言组合"
        case .translationPTRNetwork: "网络不可用，请检查连接后重试"
        case .translationPTRTimeout: "翻译超时，请稍后重试"
        case .missingPTRCredential: "尚未配置翻译服务密钥，已使用离线词典"
        case .unsupportedPTRContent: "离线词典暂未收录这段内容，请配置云端翻译服务后重试"
        case .permissionPTRDenied: "权限未开启，请前往系统设置允许访问"
        case .mediaPTRUnavailable: "当前设备无法使用该媒体能力"
        case .quotaPTRExceeded: "今日免费额度已用完，订阅会员后可继续使用"
        case .aiPTRUnavailable: "智能服务暂不可用，请稍后重试"
        case .storePTRUnavailable: "暂时无法连接 App Store，请稍后重试"
        case .invalidPTRInput: "输入内容不符合要求"
        case .languagePTRNotDetected: "未能识别源语言，请手动选择语言"
        }
    }
}
