import XCTest

final class RoleAccessUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func test_authorized_default_user_sees_only_allowed_role_scope() throws {
        let app = XCUIApplication.makeApp(with: ["--ui-testing-start-authorized"])
        app.launch()
        app.activateForTesting()

        XCTAssertTrue(app.hasIdentifier("authorized.section.myTickets", timeout: 8))
        XCTAssertTrue(app.hasIdentifier("authorized.section.createTicket", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.settings", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.profile", timeout: 2))
        XCTAssertFalse(app.hasIdentifier("authorized.section.allTickets", timeout: 1))
        XCTAssertFalse(app.hasIdentifier("authorized.section.users", timeout: 1))
    }

    @MainActor
    func test_default_user_after_login_does_not_see_support_and_admin_tabs() throws {
        let app = XCUIApplication.makeApp(with: ["--ui-testing-start-authorized"])
        app.launch()
        app.activateForTesting()

        XCTAssertTrue(app.hasIdentifier("authorized.section.myTickets", timeout: 8))
        XCTAssertTrue(app.hasIdentifier("authorized.section.createTicket", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.settings", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.profile", timeout: 2))
        XCTAssertFalse(app.hasIdentifier("authorized.section.allTickets", timeout: 1))
        XCTAssertFalse(app.hasIdentifier("authorized.section.users", timeout: 1))
    }

    @MainActor
    func test_support_employee_sees_all_tickets_but_not_create_ticket_or_users() throws {
        let app = XCUIApplication.makeApp(
            with: [
                "--ui-testing-start-authorized",
                "--ui-testing-role-support"
            ]
        )
        app.launch()
        app.activateForTesting()

        XCTAssertTrue(app.hasIdentifier("authorized.section.myTickets", timeout: 8))
        XCTAssertTrue(app.hasIdentifier("authorized.section.allTickets", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.settings", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.profile", timeout: 2))
        XCTAssertFalse(app.hasIdentifier("authorized.section.createTicket", timeout: 1))
        XCTAssertFalse(app.hasIdentifier("authorized.section.users", timeout: 1))
    }

    @MainActor
    func test_administrator_sees_all_tickets_and_users_but_not_create_ticket() throws {
        let app = XCUIApplication.makeApp(
            with: [
                "--ui-testing-start-authorized",
                "--ui-testing-role-admin"
            ]
        )
        app.launch()
        app.activateForTesting()

        XCTAssertTrue(app.hasIdentifier("authorized.section.myTickets", timeout: 8))
        XCTAssertTrue(app.hasIdentifier("authorized.section.allTickets", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.users", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.settings", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("authorized.section.profile", timeout: 2))
        XCTAssertFalse(app.hasIdentifier("authorized.section.createTicket", timeout: 1))
    }

    @MainActor
    func test_default_user_cannot_open_foreign_ticket_details() throws {
        let app = XCUIApplication.makeApp(
            with: [
                "--ui-testing-start-authorized",
                "--ui-testing-open-foreign-ticket"
            ]
        )
        app.launch()
        app.activateForTesting()

        XCTAssertTrue(app.hasIdentifier("ticketDetails.restricted.section", timeout: 8))
        XCTAssertTrue(app.hasIdentifier("ticketDetails.restricted.header", timeout: 2))
        XCTAssertTrue(app.hasIdentifier("ticketDetails.restricted.message", timeout: 2))
        XCTAssertFalse(app.hasIdentifier("ticketDetails.accessible.header", timeout: 1))
    }
}
