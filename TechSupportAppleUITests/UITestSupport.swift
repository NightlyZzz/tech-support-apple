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

    func hasIdentifier(_ identifier: String, timeout: TimeInterval = 2) -> Bool {
        descendants(matching: .any).matching(identifier: identifier).firstMatch.waitForExistence(timeout: timeout)
    }

    func activateForTesting() {
        activate()
    }
}

extension XCUIElement {
    func waitUntilExists(timeout: TimeInterval = 5) {
        XCTAssertTrue(waitForExistence(timeout: timeout))
    }

    func tapSafely() {
        waitUntilExists()
        if !isHittable {
            coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).click()
            return
        }
        click()
    }

    func clearAndEnterText(_ text: String) {
        waitUntilExists()
        tapSafely()

        if let currentValue = value as? String, !currentValue.isEmpty, currentValue != placeholderValue {
            let deleteSequence = String(repeating: XCUIKeyboardKey.delete.rawValue, count: currentValue.count)
            typeText(deleteSequence)
        }

        typeText(text)
    }

    private var placeholderValue: String? {
        value as? String
    }
}
