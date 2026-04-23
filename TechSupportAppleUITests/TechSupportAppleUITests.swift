import XCTest

final class TechSupportAppleUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func test_application_launches() throws {
        let app = XCUIApplication.makeApp()
        app.launch()

        XCTAssertTrue(
            app.buttons["Войти"].waitForExistence(timeout: 5) ||
            app.buttons["Профиль"].waitForExistence(timeout: 5)
        )
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication.makeApp().launch()
        }
    }
}
