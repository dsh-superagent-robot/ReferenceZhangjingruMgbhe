// Architecture: PortsAndAdapters
// Layer: Test / UI

import XCTest

final class PTRAppUITests: XCTestCase {
    private var appPTRValue: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        appPTRValue = XCUIApplication()
        appPTRValue.launchArguments = ["-PTRResetState"]
        addUIInterruptionMonitor(withDescription: "系统权限弹窗") { alertPTRValue in
            for labelPTRValue in ["允许", "好", "OK", "Allow", "允许访问所有照片"] {
                let buttonPTRValue = alertPTRValue.buttons[labelPTRValue]
                if buttonPTRValue.exists {
                    buttonPTRValue.tap()
                    return true
                }
            }
            return false
        }
        appPTRValue.launch()
    }

    private func capturePTR(_ namePTRValue: String) {
        let attachmentPTRValue = XCTAttachment(screenshot: appPTRValue.screenshot())
        attachmentPTRValue.name = namePTRValue
        attachmentPTRValue.lifetime = .keepAlways
        add(attachmentPTRValue)
    }

    private func finishOnboardingPTR() {
        let skipPTRValue = appPTRValue.buttons["跳过"]
        if skipPTRValue.waitForExistence(timeout: 8) {
            skipPTRValue.tap()
        } else if appPTRValue.buttons["以后再说"].waitForExistence(timeout: 3) {
            appPTRValue.buttons["以后再说"].tap()
        }
        XCTAssertTrue(appPTRValue.buttons["ptr.home.translate"].waitForExistence(timeout: 5))
    }

    private func openSidebarItemPTR(_ identifierPTRValue: String) {
        if appPTRValue.buttons["ptr.menu"].exists {
            appPTRValue.buttons["ptr.menu"].tap()
        }
        let itemPTRValue = appPTRValue.buttons["ptr.sidebar.item.\(identifierPTRValue)"]
        XCTAssertTrue(itemPTRValue.waitForExistence(timeout: 4))
        itemPTRValue.tap()
    }

    private func assertPTRSingleNavigationPTR() {
        XCTAssertEqual(appPTRValue.buttons.matching(identifier: "ptr.back").count, 1)
        XCTAssertEqual(appPTRValue.navigationBars.count, 0)
    }

    func testPTROnboardingHasThreePagesAndPaywall() {
        let headlinePTRValue = appPTRValue.staticTexts.matching(
            NSPredicate(format: "label CONTAINS %@", "跨语言沟通")
        ).firstMatch
        XCTAssertTrue(headlinePTRValue.waitForExistence(timeout: 8))
        capturePTR("onboarding-1")

        XCTAssertTrue(appPTRValue.buttons["继续"].exists)
        appPTRValue.buttons["继续"].tap()
        XCTAssertTrue(appPTRValue.staticTexts["你说的，写的，看到的"].waitForExistence(timeout: 4))
        capturePTR("onboarding-2")

        appPTRValue.buttons["继续"].tap()
        XCTAssertTrue(appPTRValue.buttons["以后再说"].waitForExistence(timeout: 4))
        XCTAssertTrue(appPTRValue.buttons["ptr.paywall.purchase"].exists)
        capturePTR("onboarding-3-paywall")

        appPTRValue.buttons["以后再说"].tap()
        XCTAssertTrue(appPTRValue.buttons["ptr.home.translate"].waitForExistence(timeout: 5))
        capturePTR("home")
    }

    func testPTRTextTranslationAndReadingMode() {
        finishOnboardingPTR()
        appPTRValue.buttons["ptr.home.entry.文本翻译"].tap()
        XCTAssertTrue(appPTRValue.textViews["ptr.translation.input"].waitForExistence(timeout: 4))
        appPTRValue.buttons["你好，很高兴认识你"].tap()
        XCTAssertTrue(appPTRValue.buttons["ptr.translate.button"].exists)
        capturePTR("translate-input")
        appPTRValue.buttons["ptr.translate.button"].tap()
        let resultPTRValue = appPTRValue.staticTexts["ptr.translation.result"]
        XCTAssertTrue(resultPTRValue.waitForExistence(timeout: 8))
        XCTAssertTrue(resultPTRValue.label.contains("Hello"))
        capturePTR("translate-result")

        openSidebarItemPTR("historyPTR")
        XCTAssertTrue(appPTRValue.staticTexts["你好，很高兴认识你"].waitForExistence(timeout: 4))
        capturePTR("history")
        appPTRValue.staticTexts["你好，很高兴认识你"].firstMatch.tap()
        XCTAssertTrue(appPTRValue.staticTexts["阅读模式"].waitForExistence(timeout: 4))
        assertPTRSingleNavigationPTR()
        capturePTR("reading-mode")
        appPTRValue.buttons["ptr.back"].tap()
        XCTAssertTrue(appPTRValue.staticTexts["历史记录"].waitForExistence(timeout: 4))
    }

    func testPTRCameraSampleOCR() {
        finishOnboardingPTR()
        openSidebarItemPTR("cameraPTR")
        let samplePTRValue = appPTRValue.buttons["ptr.camera.sample"]
        if !samplePTRValue.waitForExistence(timeout: 3) {
            appPTRValue.tap()
        }
        XCTAssertTrue(samplePTRValue.waitForExistence(timeout: 8))
        capturePTR("camera-unavailable")
        samplePTRValue.tap()
        XCTAssertTrue(appPTRValue.buttons["ptr.crop.translate"].waitForExistence(timeout: 5))
        capturePTR("camera-crop")
        appPTRValue.buttons["ptr.crop.translate"].tap()
        let resultPTRValue = appPTRValue.staticTexts.matching(
            NSPredicate(format: "label CONTAINS %@", "Excuse me, where is the restroom")
        ).firstMatch
        XCTAssertTrue(resultPTRValue.waitForExistence(timeout: 20))
        capturePTR("camera-result")
    }

    func testPTRSettingsThemeAndPaywall() {
        finishOnboardingPTR()
        openSidebarItemPTR("settingsPTR")
        XCTAssertTrue(appPTRValue.buttons["ptr.settings.theme"].waitForExistence(timeout: 4))
        capturePTR("settings")

        appPTRValue.buttons["ptr.settings.theme"].tap()
        XCTAssertTrue(appPTRValue.buttons["ptr.theme.tangerine"].waitForExistence(timeout: 4))
        assertPTRSingleNavigationPTR()
        appPTRValue.buttons["ptr.theme.tangerine"].tap()
        capturePTR("theme-tangerine")
        appPTRValue.buttons["ptr.back"].tap()

        appPTRValue.buttons["ptr.settings.theme"].waitForExistence(timeout: 4)
        XCTAssertTrue(appPTRValue.buttons["ptr.settings.languages"].exists)
        appPTRValue.buttons["ptr.settings.languages"].tap()
        XCTAssertTrue(appPTRValue.buttons["ptr.language.en"].waitForExistence(timeout: 4))
        assertPTRSingleNavigationPTR()
        capturePTR("language-list")
        appPTRValue.buttons["ptr.back"].tap()

        openSidebarItemPTR("homePTR")
        appPTRValue.buttons["ptr.home.membership"].tap()
        XCTAssertTrue(appPTRValue.buttons["ptr.paywall.close"].waitForExistence(timeout: 4))
        XCTAssertTrue(appPTRValue.buttons["ptr.paywall.purchase"].exists)
        capturePTR("paywall")
        appPTRValue.buttons["ptr.paywall.close"].tap()
        XCTAssertTrue(appPTRValue.buttons["ptr.home.translate"].waitForExistence(timeout: 4))
    }

    func testPTRNewsFlow() {
        finishOnboardingPTR()
        openSidebarItemPTR("newsPTR")
        let choosePTRValue = appPTRValue.buttons["选择频道"]
        XCTAssertTrue(choosePTRValue.waitForExistence(timeout: 5))
        capturePTR("news-empty")
        choosePTRValue.tap()
        let channelPTRValue = appPTRValue.buttons["ptr.news.channel.business-insider"]
        XCTAssertTrue(channelPTRValue.waitForExistence(timeout: 4))
        channelPTRValue.tap()
        appPTRValue.buttons["完成"].tap()
        let articlePTRValue = appPTRValue.buttons["ptr.news.article.sample-ai-language"]
        XCTAssertTrue(articlePTRValue.waitForExistence(timeout: 6))
        capturePTR("news-feed")
        articlePTRValue.tap()
        XCTAssertTrue(appPTRValue.staticTexts["人工智能正在改变我们学习语言的方式"].waitForExistence(timeout: 4))
        assertPTRSingleNavigationPTR()
        capturePTR("news-article")
        appPTRValue.buttons["ptr.back"].tap()
    }

    @objc func testPTRARDemoFlow() {
        finishOnboardingPTR()
        openSidebarItemPTR("arPTR")
        XCTAssertTrue(appPTRValue.staticTexts["此设备不支持 AR 实时翻译"].waitForExistence(timeout: 6))
        capturePTR("ar-unsupported")
        appPTRValue.buttons["查看演示卡片"].tap()
        XCTAssertTrue(appPTRValue.staticTexts.matching(
            NSPredicate(format: "label CONTAINS %@", "你好，很高兴认识你")
        ).firstMatch.waitForExistence(timeout: 6))
        capturePTR("ar-demo-card")
        appPTRValue.buttons["翻译这些文字"].tap()
        XCTAssertTrue(appPTRValue.staticTexts.matching(
            NSPredicate(format: "label CONTAINS %@", "Hello, nice to meet you")
        ).firstMatch.waitForExistence(timeout: 8))
        capturePTR("ar-translated")
    }

    @objc func testPTRChatAssistant() {
        finishOnboardingPTR()
        openSidebarItemPTR("chatPTR")
        XCTAssertTrue(appPTRValue.staticTexts["有什么可以帮你的？"].waitForExistence(timeout: 5))
        capturePTR("chat-empty")
        let suggestionPTRValue = appPTRValue.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", "用英语怎么说")
        ).firstMatch
        XCTAssertTrue(suggestionPTRValue.waitForExistence(timeout: 4))
        suggestionPTRValue.tap()
        XCTAssertTrue(appPTRValue.staticTexts.matching(
            NSPredicate(format: "label CONTAINS %@", "Hello, nice to meet you")
        ).firstMatch.waitForExistence(timeout: 12))
        capturePTR("chat-answer")
        appPTRValue.buttons["ptr.chat.reset"].tap()
        XCTAssertTrue(appPTRValue.alerts.firstMatch.waitForExistence(timeout: 3))
        appPTRValue.alerts.firstMatch.buttons["重置"].tap()
        XCTAssertTrue(appPTRValue.staticTexts["有什么可以帮你的？"].waitForExistence(timeout: 4))
    }

    @objc func testPTRConversationManualFlow() {
        finishOnboardingPTR()
        openSidebarItemPTR("settingsPTR")
        XCTAssertTrue(appPTRValue.buttons["ptr.settings.languages"].waitForExistence(timeout: 4))
        appPTRValue.buttons["ptr.settings.languages"].tap()
        XCTAssertTrue(appPTRValue.buttons["ptr.language.en"].waitForExistence(timeout: 4))
        appPTRValue.buttons["ptr.language.en"].tap()
        openSidebarItemPTR("conversationPTR")
        XCTAssertTrue(appPTRValue.staticTexts["选择对话模式"].waitForExistence(timeout: 5))
        capturePTR("conversation-mode")
        let manualPTRValue = appPTRValue.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", "手动模式")
        ).firstMatch
        XCTAssertTrue(manualPTRValue.waitForExistence(timeout: 3))
        manualPTRValue.tap()
        let inputPTRValue = appPTRValue.textFields.firstMatch
        XCTAssertTrue(inputPTRValue.waitForExistence(timeout: 3))
        inputPTRValue.tap()
        inputPTRValue.typeText("Hello")
        appPTRValue.buttons["ptr.conversation.send"].tap()
        XCTAssertTrue(appPTRValue.staticTexts["你好"].waitForExistence(timeout: 8))
        capturePTR("conversation-translated")
    }

    @objc func testPTRDarkAppearance() {
        finishOnboardingPTR()
        openSidebarItemPTR("settingsPTR")
        XCTAssertTrue(appPTRValue.buttons["ptr.settings.theme"].waitForExistence(timeout: 4))
        appPTRValue.buttons["ptr.settings.theme"].tap()
        let darkPTRValue = appPTRValue.buttons["深色"]
        XCTAssertTrue(darkPTRValue.waitForExistence(timeout: 4))
        darkPTRValue.tap()
        capturePTR("theme-dark")
        appPTRValue.buttons["ptr.back"].tap()
        capturePTR("settings-dark")
    }

    @objc func testPTRDeepLinkHistory() {
        finishOnboardingPTR()
        Thread.sleep(forTimeInterval: 1.0)
        appPTRValue.terminate()
        appPTRValue.launchArguments = ["-PTRDeepLink", "portabletranslator://translation"]
        appPTRValue.launch()
        XCTAssertTrue(appPTRValue.staticTexts["历史记录"].waitForExistence(timeout: 8))
        capturePTR("deeplink-history")
    }

    @objc func testPTRMembershipCenter() {
        finishOnboardingPTR()
        openSidebarItemPTR("membershipPTR")
        XCTAssertTrue(appPTRValue.staticTexts["会员中心"].waitForExistence(timeout: 5))
        XCTAssertTrue(appPTRValue.buttons["查看订阅方案"].exists)
        capturePTR("membership")
        appPTRValue.buttons["查看订阅方案"].tap()
        XCTAssertTrue(appPTRValue.buttons["ptr.paywall.close"].waitForExistence(timeout: 4))
        capturePTR("membership-paywall")
        appPTRValue.buttons["ptr.paywall.close"].tap()
        XCTAssertTrue(appPTRValue.staticTexts["会员中心"].waitForExistence(timeout: 4))
    }
}
