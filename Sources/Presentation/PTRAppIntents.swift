// Architecture: PortsAndAdapters
// Layer: Presentation / System Integration

import Foundation
import AppIntents

struct PTRTextIntent: AppIntent {
    static var title: LocalizedStringResource { "文本翻译" }
    static var description: IntentDescription { IntentDescription("打开随身翻译器的文本翻译页面") }
    static var openAppWhenRun: Bool { true }

    func perform() async throws -> some IntentResult {
        await MainActor.run {
            NotificationCenter.default.post(
                name: .ptrOpenRoute,
                object: nil,
                userInfo: ["section": AppPTRSection.translatePTR.rawValue]
            )
        }
        return .result(dialog: "已打开文本翻译")
    }
}

struct PTRCameraIntent: AppIntent {
    static var title: LocalizedStringResource { "相机翻译" }
    static var description: IntentDescription { IntentDescription("打开随身翻译器的相机取景页") }
    static var openAppWhenRun: Bool { true }

    func perform() async throws -> some IntentResult {
        await MainActor.run {
            NotificationCenter.default.post(
                name: .ptrOpenRoute,
                object: nil,
                userInfo: ["section": AppPTRSection.cameraPTR.rawValue]
            )
        }
        return .result(dialog: "已打开相机翻译")
    }
}

struct PTRConversationIntent: AppIntent {
    static var title: LocalizedStringResource { "对话翻译" }
    static var description: IntentDescription { IntentDescription("打开随身翻译器的双向对话翻译") }
    static var openAppWhenRun: Bool { true }

    func perform() async throws -> some IntentResult {
        await MainActor.run {
            NotificationCenter.default.post(
                name: .ptrOpenRoute,
                object: nil,
                userInfo: ["section": AppPTRSection.conversationPTR.rawValue]
            )
        }
        return .result(dialog: "已打开对话翻译")
    }
}

struct PTRHistoryIntent: AppIntent {
    static var title: LocalizedStringResource { "翻译历史" }
    static var description: IntentDescription { IntentDescription("查看随身翻译器保存的翻译记录") }
    static var openAppWhenRun: Bool { true }

    func perform() async throws -> some IntentResult {
        await MainActor.run {
            NotificationCenter.default.post(
                name: .ptrOpenRoute,
                object: nil,
                userInfo: ["section": AppPTRSection.historyPTR.rawValue]
            )
        }
        return .result(dialog: "已打开翻译历史")
    }
}

struct PTRAppShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
                intent: PTRTextIntent(),
                phrases: [
                    "用\(.applicationName)翻译文字",
                    "打开\(.applicationName)文本翻译"
                ],
                shortTitle: "文本翻译",
                systemImageName: "character.book.closed"
            )
            AppShortcut(
                intent: PTRCameraIntent(),
                phrases: [
                    "用\(.applicationName)拍照翻译",
                    "打开\(.applicationName)相机翻译"
                ],
                shortTitle: "相机翻译",
                systemImageName: "camera"
            )
            AppShortcut(
                intent: PTRConversationIntent(),
                phrases: [
                    "用\(.applicationName)开启对话翻译",
                    "打开\(.applicationName)对话翻译"
                ],
                shortTitle: "对话翻译",
                systemImageName: "person.2.wave.2"
            )
            AppShortcut(
                intent: PTRHistoryIntent(),
                phrases: [
                    "查看\(.applicationName)翻译历史",
                    "打开\(.applicationName)历史记录"
                ],
                shortTitle: "历史记录",
                systemImageName: "clock.arrow.circlepath"
            )
    }
}
