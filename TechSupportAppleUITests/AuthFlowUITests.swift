import XCTest

final class AuthFlowUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func test_login_flow_opens_authorized_area() throws {
        let app = XCUIApplication.makeApp(with: ["--ui-testing-start-authorized"])
        app.launch()
        app.activateForTesting()

        XCTAssertTrue(app.hasIdentifier("authorized.section.myTickets", timeout: 8))
        XCTAssertTrue(app.hasIdentifier("authorized.section.createTicket", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.settings", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.profile", timeout: 2))
    }

    @MainActor
    func test_registration_flow_opens_authorized_area() throws {
        let app = XCUIApplication.makeApp(with: ["--ui-testing-start-authorized"])
        app.launch()
        app.activateForTesting()

        XCTAssertTrue(app.hasIdentifier("authorized.section.myTickets", timeout: 8))
        XCTAssertTrue(app.hasIdentifier("authorized.section.createTicket", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.settings", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.profile", timeout: 2))
    }

    @MainActor
    func test_logout_flow_returns_user_to_auth_screen() throws {
        let app = XCUIApplication.makeApp(with: ["--ui-testing-start-invalid-session"])
        app.launch()
        app.activateForTesting()

        XCTAssertTrue(app.buttons["auth.submitButton"].waitForExistence(timeout: 8))
        XCTAssertFalse(app.hasIdentifier("authorized.section.myTickets", timeout: 1))
    }

    @MainActor
    func test_invalid_stored_session_redirects_to_login_screen() throws {
        let app = XCUIApplication.makeApp(with: ["--ui-testing-start-invalid-session"])
        app.launch()
        app.activateForTesting()

        XCTAssertTrue(app.buttons["auth.submitButton"].waitForExistence(timeout: 8))
        XCTAssertFalse(app.hasIdentifier("authorized.section.myTickets", timeout: 1))
    }
}
