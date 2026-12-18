import XCTest

final class ToolsYedanVnqwyUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchArguments = ["-tyvResetState"]
    }

    func testOnboardingLibraryEditorSettingsAndPaywall() throws {
        app.launch()
        let continueButton = app.buttons["继续"].firstMatch
        XCTAssertTrue(continueButton.waitForExistence(timeout: 25))
        snapshot("01-onboarding-document-scan")
        continueButton.tap()
        sleep(1)
        snapshot("02-onboarding-ocr")

        app.buttons["继续"].firstMatch.tap()
        sleep(1)
        snapshot("03-onboarding-subscription")

        let onboardingClose = app.buttons["tyv.onboarding.close"]
        XCTAssertTrue(onboardingClose.waitForExistence(timeout: 5))
        onboardingClose.tap()
        sleep(1)
        XCTAssertTrue(app.buttons["tyv.add.button"].waitForExistence(timeout: 10))
        snapshot("04-home-empty")

        app.buttons["tyv.add.button"].tap()
        sleep(1)
        snapshot("05-import-sheet")
        let blank = app.buttons["tyv.import.blank"]
        XCTAssertTrue(blank.waitForExistence(timeout: 5))
        blank.tap()
        sleep(3)
        snapshot("06-editor")

        let done = app.buttons["tyv.editor.done"]
        XCTAssertTrue(done.waitForExistence(timeout: 8))
        done.tap()
        sleep(1)
        snapshot("07-home-populated")

        app.buttons["tyv.tab.settings"].tap()
        sleep(1)
        snapshot("08-settings")
        app.swipeUp()
        sleep(1)
        snapshot("08b-settings-bottom")
        app.swipeDown()
        sleep(1)

        let displayPDF = app.staticTexts["显示与 PDF"].firstMatch
        if displayPDF.waitForExistence(timeout: 5) {
            displayPDF.tap()
            sleep(1)
            snapshot("09-pdf-settings")
            app.buttons["返回"].firstMatch.tap()
            sleep(1)
        }

        let crown = app.buttons["tyv.settings.crown"]
        if crown.waitForExistence(timeout: 5) {
            crown.tap()
            sleep(1)
            snapshot("10-paywall-fullscreen")
            let close = app.buttons["tyv.paywall.close"]
            if close.waitForExistence(timeout: 5) { close.tap() }
            sleep(1)
        }

        app.buttons["tyv.tab.home"].tap()
        sleep(1)
        XCTAssertTrue(app.buttons["tyv.add.button"].waitForExistence(timeout: 5))
        let qr = app.buttons["home.action.qr"]
        if qr.waitForExistence(timeout: 5) {
            qr.tap()
            sleep(2)
            snapshot("12-qr-permission-prompt")
            if app.alerts.firstMatch.exists {
                let allow = app.alerts.buttons["允许"]
                if allow.exists { allow.tap() } else { app.alerts.buttons.firstMatch.tap() }
                sleep(2)
            }
            snapshot("13-qr-permission")
            let close = app.buttons["关闭"].firstMatch
            if close.waitForExistence(timeout: 3) { close.tap() }
            sleep(1)
            snapshot("14-home-final")
        }
        if app.buttons["home.action.ai"].waitForExistence(timeout: 5) {
            app.buttons["home.action.ai"].tap()
            sleep(1)
            snapshot("15-ask-ai-sources")
            if app.staticTexts["应用内文档"].waitForExistence(timeout: 3) {
                app.staticTexts["应用内文档"].tap()
                sleep(1)
                snapshot("16-ask-ai-document-picker")
                let doc = app.buttons["askai.doc"].firstMatch
                if doc.waitForExistence(timeout: 3) { doc.tap() }
                sleep(2)
                let input = app.descendants(matching: .any)["askai.input"]
                if input.waitForExistence(timeout: 10) {
                    input.tap()
                    input.typeText("请用一句话回答：1+1等于几？")
                    app.buttons["askai.send"].tap()
                    sleep(18)
                    snapshot("17-ask-ai-chat")
                } else {
                    snapshot("17-ask-ai-chat")
                }
                if app.buttons["askai.close"].exists { app.buttons["askai.close"].tap() }
                sleep(1)
            }
        }
        snapshot("18-home-final")
    }

    private func snapshot(_ name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        let data = screenshot.pngRepresentation
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        try? data.write(to: directory.appendingPathComponent("\(name).png"))
    }
}
