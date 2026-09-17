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

    // MARK: - 响应式布局

    /// 主界面核心控件在当前窗口尺寸下可见、可点击且不被窗口裁切。
    @MainActor
    func testPrimaryControlsVisibleAndUnclipped() {
        let app = XCUIApplication()
        app.launch()

        let startButton = app.buttons["开始默写"]
        XCTAssertTrue(startButton.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["简单默"].exists)
        XCTAssertTrue(app.textViews["默写内容"].exists)

        let settingsButton = app.buttons["设置"]
        XCTAssertTrue(settingsButton.exists)
        XCTAssertTrue(settingsButton.isHittable)
        XCTAssertTrue(startButton.isHittable)

        assertUnclipped(startButton, in: app.frame)
    }

    /// 主要内容水平居中（iPad 宽屏下内容不应跑到窗口左侧）。
    @MainActor
    func testMainContentStaysCentered() {
        let app = XCUIApplication()
        app.launch()

        let input = app.textViews["默写内容"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        let window = app.frame
        XCTAssertEqual(
            input.frame.midX,
            window.midX,
            accuracy: window.width * 0.1 + 10,
            "默写内容输入框应大致水平居中"
        )
    }

    /// 旋转到横屏后主界面仍正常：控件可见、可点击、无裁切。
    @MainActor
    func testRotationKeepsPrimaryControlsUsable() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.buttons["开始默写"].waitForExistence(timeout: 5))

        for orientation: UIDeviceOrientation in [.landscapeLeft, .portrait] {
            XCUIDevice.shared.orientation = orientation
            sleep(1) // 等待旋转动画与布局稳定

            let startButton = app.buttons["开始默写"]
            let settingsButton = app.buttons["设置"]
            XCTAssertTrue(app.staticTexts["简单默"].exists)
            XCTAssertTrue(app.textViews["默写内容"].exists)
            XCTAssertTrue(settingsButton.isHittable)
            XCTAssertTrue(startButton.isHittable)
            assertUnclipped(startButton, in: app.frame)
        }
    }

    /// 默写界面的两个操作按钮在任何窗口宽度下都可用、无裁切；
    /// 结束后能回到主界面。
    @MainActor
    func testDictationActionButtonsRemainUsable() {
        let app = XCUIApplication()
        app.launch()

        let startButton = app.buttons["开始默写"]
        XCTAssertTrue(startButton.waitForExistence(timeout: 5))
        startButton.tap()

        let nextButton = app.buttons["下一个"]
        XCTAssertTrue(nextButton.waitForExistence(timeout: 5))
        let repeatButton = app.buttons["重复读两遍"]
        XCTAssertTrue(repeatButton.exists)
        XCTAssertTrue(nextButton.isHittable)
        XCTAssertTrue(repeatButton.isHittable)

        let window = app.frame
        assertUnclipped(nextButton, in: window)
        assertUnclipped(repeatButton, in: window)
        // 两个按钮不应严重挤压：均保留可读宽度。
        XCTAssertGreaterThan(nextButton.frame.width, 40)
        XCTAssertGreaterThan(repeatButton.frame.width, 40)

        app.buttons["结束"].tap()
        XCTAssertTrue(app.buttons["开始默写"].waitForExistence(timeout: 5))
    }

    // MARK: - Helpers

    @MainActor
    private func assertUnclipped(_ element: XCUIElement, in window: CGRect, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertGreaterThanOrEqual(element.frame.minX, window.minX - 1, "控件左边缘超出窗口", file: file, line: line)
        XCTAssertLessThanOrEqual(element.frame.maxX, window.maxX + 1, "控件右边缘超出窗口", file: file, line: line)
    }
}
