import XCTest
@testable import TechSupportApple

@MainActor
final class AppAuthorizedSectionAccessTests: XCTestCase {
    func test_default_user_available_sections_do_not_include_support_or_admin_tabs() {
        let user = AppTestingFixtures.makeTestingUser(
            id: 1,
            email: "user@example.com",
            roleId: 1
        )

        let sectionIds = AppAuthorizedSection.availableSections(for: user).map(\.rawValue)

        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.myTickets.rawValue))
        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.createTicket.rawValue))
        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.settings.rawValue))
        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.profile.rawValue))

        XCTAssertFalse(sectionIds.contains(AppAuthorizedSection.allTickets.rawValue))
        XCTAssertFalse(sectionIds.contains(AppAuthorizedSection.users.rawValue))
    }

    func test_support_employee_available_sections_include_all_tickets_but_not_users_or_create_ticket() {
        let employee = AppTestingFixtures.makeTestingUser(
            id: 2,
            email: "support@example.com",
            roleId: 2
        )

        let sectionIds = AppAuthorizedSection.availableSections(for: employee).map(\.rawValue)

        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.myTickets.rawValue))
        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.allTickets.rawValue))
        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.settings.rawValue))
        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.profile.rawValue))

        XCTAssertFalse(sectionIds.contains(AppAuthorizedSection.createTicket.rawValue))
        XCTAssertFalse(sectionIds.contains(AppAuthorizedSection.users.rawValue))
    }

    func test_administrator_available_sections_include_users_and_all_tickets() {
        let administrator = AppTestingFixtures.makeTestingUser(
            id: 3,
            email: "admin@example.com",
            roleId: 3
        )

        let sectionIds = AppAuthorizedSection.availableSections(for: administrator).map(\.rawValue)

        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.myTickets.rawValue))
        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.allTickets.rawValue))
        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.users.rawValue))
        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.settings.rawValue))
        XCTAssertTrue(sectionIds.contains(AppAuthorizedSection.profile.rawValue))

        XCTAssertFalse(sectionIds.contains(AppAuthorizedSection.createTicket.rawValue))
    }
}
