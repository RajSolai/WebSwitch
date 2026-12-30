//
//  WebSwitchUITests.swift
//  WebSwitchUITests
//

import XCTest

final class WebSwitchUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testOnboardingAppearsOnFirstLaunch() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--reset-onboarding"]
        app.launch()

        XCTAssertTrue(app.staticTexts["WebSwitch"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Choose a browser every time you open a link."].exists)
    }

    @MainActor
    func testPickerAppearsForPreviewURL() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--preview-url", "https://www.github.com/RajSolai/WebSwitch"]
        app.launch()

        XCTAssertTrue(app.staticTexts["github.com"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["OPEN IN"].exists)
        XCTAssertTrue(app.buttons["Safari"].exists)
    }
}
