import XCTest

extension XCUIApplication {
    static func makeApp(with arguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing"] + arguments
        return app
    }

    func hasButton(_ title: String) -> Bool {
        buttons[title].exists
    }

    func hasStaticText(_ title: String) -> Bool {
        staticTexts[title].exists
    }

    func hasElement(_ title: String) -> Bool {
        hasButton(title) || hasStaticText(title)
    }
}

extension XCUIElement {
    func waitUntilExists(timeout: TimeInterval = 5) {
        XCTAssertTrue(waitForExistence(timeout: timeout))
    }

    func enterText(_ text: String) {
        tap()
        typeText(text)
    }
}
