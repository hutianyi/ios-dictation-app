import XCTest

final class DictationAppUITests: XCTestCase {
    @MainActor
    func testLaunches() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.staticTexts["默写小程序"].exists)
    }
}
