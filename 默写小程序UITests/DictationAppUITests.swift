import XCTest

final class DictationAppUITests: XCTestCase {
    @MainActor
    func testLaunches() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.staticTexts["简单默"].exists)
    }

    @MainActor
    func testClearButtonClearsInput() {
        let app = XCUIApplication()
        app.launch()

        let input = app.textViews["默写内容"]
        let clearButton = app.buttons["clearInputButton"]
        XCTAssertTrue(input.exists)
        XCTAssertTrue(clearButton.exists)
        XCTAssertTrue(clearButton.isEnabled)

        clearButton.tap()
        XCTAssertEqual(input.value as? String, "")
        XCTAssertFalse(clearButton.isEnabled)

        input.tap()
        input.typeText("新词")
        XCTAssertTrue(clearButton.isEnabled)
    }
}
