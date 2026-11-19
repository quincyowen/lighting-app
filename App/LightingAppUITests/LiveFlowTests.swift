import XCTest

final class LiveFlowTests: XCTestCase {
    func testDesignAndLiveControls() {
        let app = XCUIApplication()
        app.launchArguments = ["-LightingSample"]
        app.launch()

        let design = app.buttons["design-tab"]
        XCTAssertTrue(design.waitForExistence(timeout: 8))
        let add = app.buttons["add-fixture"]
        XCTAssertTrue(add.waitForExistence(timeout: 4))
        XCTAssertTrue(add.isEnabled)

        app.buttons["live-tab"].click()
        let go = app.buttons["go-button"]
        XCTAssertTrue(go.waitForExistence(timeout: 4))
        go.click()
        XCTAssertTrue(app.buttons["back-button"].exists)
        XCTAssertTrue(app.buttons["blackout-button"].exists)

        app.buttons["lock-button"].click()
        app.buttons["design-tab"].click()
        XCTAssertFalse(app.buttons["add-fixture"].isEnabled)
    }
}
