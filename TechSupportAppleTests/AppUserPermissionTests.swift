import XCTest
@testable import TechSupportApple

@MainActor
final class AppUserPermissionTests: XCTestCase {
    func test_default_user_permissions_are_limited_to_own_tickets() {
        let user = AppTestingFixtures.makeTestingUser(
            id: 10,
            email: "user@example.com",
            roleId: 1
        )

        let ownPendingTicket = makeTicket(
            id: 100,
            senderId: 10,
            employeeId: nil,
            statusId: 1,
            statusName: "Не рассмотрен"
        )

        let foreignTicket = makeTicket(
            id: 101,
            senderId: 55,
            employeeId: 77,
            statusId: 2,
            statusName: "На рассмотрении"
        )

        XCTAssertTrue(user.canCreateTickets)
        XCTAssertFalse(user.canViewAllTickets)
        XCTAssertFalse(user.canManageUsers)

        XCTAssertTrue(user.canOpen(ticket: ownPendingTicket))
        XCTAssertFalse(user.canOpen(ticket: foreignTicket))

        XCTAssertTrue(user.canWriteInConversation(for: ownPendingTicket))
        XCTAssertFalse(user.canManageStatus(for: ownPendingTicket))
        XCTAssertFalse(user.canTakeInProgress(ticket: ownPendingTicket))
    }

    func test_support_employee_permissions_are_limited_to_assigned_tickets() {
        let employee = AppTestingFixtures.makeTestingUser(
            id: 20,
            email: "support@example.com",
            roleId: 2
        )

        let assignedInReviewTicket = makeTicket(
            id: 200,
            senderId: 10,
            employeeId: 20,
            statusId: 2,
            statusName: "На рассмотрении"
        )

        let assignedClosedTicket = makeTicket(
            id: 201,
            senderId: 10,
            employeeId: 20,
            statusId: 3,
            statusName: "Выполнен"
        )

        let unassignedPendingTicket = makeTicket(
            id: 202,
            senderId: 10,
            employeeId: nil,
            statusId: 1,
            statusName: "Не рассмотрен"
        )

        XCTAssertFalse(employee.canCreateTickets)
        XCTAssertTrue(employee.canViewAllTickets)
        XCTAssertFalse(employee.canManageUsers)

        XCTAssertTrue(employee.canOpen(ticket: assignedInReviewTicket))
        XCTAssertFalse(employee.canOpen(ticket: unassignedPendingTicket))

        XCTAssertTrue(employee.canOpenFromAllTicketsList(ticket: assignedInReviewTicket))
        XCTAssertFalse(employee.canOpenFromAllTicketsList(ticket: unassignedPendingTicket))

        XCTAssertTrue(employee.canWriteInConversation(for: assignedInReviewTicket))
        XCTAssertFalse(employee.canWriteInConversation(for: assignedClosedTicket))

        XCTAssertTrue(employee.canManageStatus(for: assignedInReviewTicket))
        XCTAssertTrue(employee.canTakeInProgress(ticket: unassignedPendingTicket))
    }

    func test_administrator_permissions_are_broad_but_follow_ticket_status_for_conversation() {
        let administrator = AppTestingFixtures.makeTestingUser(
            id: 30,
            email: "admin@example.com",
            roleId: 3
        )

        let pendingTicket = makeTicket(
            id: 300,
            senderId: 10,
            employeeId: nil,
            statusId: 1,
            statusName: "Не рассмотрен"
        )

        let inReviewTicket = makeTicket(
            id: 301,
            senderId: 10,
            employeeId: 20,
            statusId: 2,
            statusName: "На рассмотрении"
        )

        let closedTicket = makeTicket(
            id: 302,
            senderId: 10,
            employeeId: 20,
            statusId: 3,
            statusName: "Выполнен"
        )

        XCTAssertFalse(administrator.canCreateTickets)
        XCTAssertTrue(administrator.canViewAllTickets)
        XCTAssertTrue(administrator.canManageUsers)

        XCTAssertTrue(administrator.canOpen(ticket: pendingTicket))
        XCTAssertTrue(administrator.canOpen(ticket: inReviewTicket))
        XCTAssertTrue(administrator.canOpen(ticket: closedTicket))

        XCTAssertFalse(administrator.canWriteInConversation(for: pendingTicket))
        XCTAssertTrue(administrator.canWriteInConversation(for: inReviewTicket))
        XCTAssertFalse(administrator.canWriteInConversation(for: closedTicket))

        XCTAssertTrue(administrator.canManageStatus(for: pendingTicket))
        XCTAssertTrue(administrator.canTakeInProgress(ticket: pendingTicket))
    }

    func test_can_take_in_progress_is_available_only_for_support_roles_and_unassigned_pending_ticket() {
        let defaultUser = AppTestingFixtures.makeTestingUser(
            id: 40,
            email: "user2@example.com",
            roleId: 1
        )
        let supportEmployee = AppTestingFixtures.makeTestingUser(
            id: 41,
            email: "support2@example.com",
            roleId: 2
        )
        let administrator = AppTestingFixtures.makeTestingUser(
            id: 42,
            email: "admin2@example.com",
            roleId: 3
        )

        let pendingUnassignedTicket = makeTicket(
            id: 400,
            senderId: 11,
            employeeId: nil,
            statusId: 1,
            statusName: "Не рассмотрен"
        )

        let pendingAssignedTicket = makeTicket(
            id: 401,
            senderId: 11,
            employeeId: 41,
            statusId: 1,
            statusName: "Не рассмотрен"
        )

        let inReviewUnassignedTicket = makeTicket(
            id: 402,
            senderId: 11,
            employeeId: nil,
            statusId: 2,
            statusName: "На рассмотрении"
        )

        XCTAssertFalse(defaultUser.canTakeInProgress(ticket: pendingUnassignedTicket))
        XCTAssertTrue(supportEmployee.canTakeInProgress(ticket: pendingUnassignedTicket))
        XCTAssertTrue(administrator.canTakeInProgress(ticket: pendingUnassignedTicket))

        XCTAssertFalse(supportEmployee.canTakeInProgress(ticket: pendingAssignedTicket))
        XCTAssertFalse(administrator.canTakeInProgress(ticket: inReviewUnassignedTicket))
    }

    func test_default_user_can_write_only_in_own_pending_or_in_review_ticket() {
        let user = AppTestingFixtures.makeTestingUser(
            id: 60,
            email: "default@example.com",
            roleId: 1
        )

        let ownPendingTicket = makeTicket(
            id: 500,
            senderId: 60,
            employeeId: nil,
            statusId: 1,
            statusName: "Не рассмотрен"
        )

        let ownInReviewTicket = makeTicket(
            id: 501,
            senderId: 60,
            employeeId: 99,
            statusId: 2,
            statusName: "На рассмотрении"
        )

        let ownResolvedTicket = makeTicket(
            id: 502,
            senderId: 60,
            employeeId: 99,
            statusId: 3,
            statusName: "Выполнен"
        )

        let foreignPendingTicket = makeTicket(
            id: 503,
            senderId: 61,
            employeeId: nil,
            statusId: 1,
            statusName: "Не рассмотрен"
        )

        XCTAssertTrue(user.canWriteInConversation(for: ownPendingTicket))
        XCTAssertTrue(user.canWriteInConversation(for: ownInReviewTicket))
        XCTAssertFalse(user.canWriteInConversation(for: ownResolvedTicket))
        XCTAssertFalse(user.canWriteInConversation(for: foreignPendingTicket))
    }

    func test_support_employee_can_manage_status_only_for_assigned_ticket() {
        let employee = AppTestingFixtures.makeTestingUser(
            id: 70,
            email: "support-status@example.com",
            roleId: 2
        )

        let assignedPendingTicket = makeTicket(
            id: 600,
            senderId: 1,
            employeeId: 70,
            statusId: 1,
            statusName: "Не рассмотрен"
        )

        let assignedResolvedTicket = makeTicket(
            id: 601,
            senderId: 1,
            employeeId: 70,
            statusId: 3,
            statusName: "Выполнен"
        )

        let unassignedTicket = makeTicket(
            id: 602,
            senderId: 1,
            employeeId: nil,
            statusId: 1,
            statusName: "Не рассмотрен"
        )

        let anotherEmployeeTicket = makeTicket(
            id: 603,
            senderId: 1,
            employeeId: 71,
            statusId: 2,
            statusName: "На рассмотрении"
        )

        XCTAssertTrue(employee.canManageStatus(for: assignedPendingTicket))
        XCTAssertTrue(employee.canManageStatus(for: assignedResolvedTicket))
        XCTAssertFalse(employee.canManageStatus(for: unassignedTicket))
        XCTAssertFalse(employee.canManageStatus(for: anotherEmployeeTicket))
    }

    func test_can_open_from_all_tickets_list_respects_role_boundaries() {
        let defaultUser = AppTestingFixtures.makeTestingUser(
            id: 80,
            email: "default-list@example.com",
            roleId: 1
        )

        let supportEmployee = AppTestingFixtures.makeTestingUser(
            id: 81,
            email: "support-list@example.com",
            roleId: 2
        )

        let administrator = AppTestingFixtures.makeTestingUser(
            id: 82,
            email: "admin-list@example.com",
            roleId: 3
        )

        let assignedToSupportTicket = makeTicket(
            id: 700,
            senderId: 10,
            employeeId: 81,
            statusId: 2,
            statusName: "На рассмотрении"
        )

        let unassignedTicket = makeTicket(
            id: 701,
            senderId: 10,
            employeeId: nil,
            statusId: 1,
            statusName: "Не рассмотрен"
        )

        let anotherEmployeeTicket = makeTicket(
            id: 702,
            senderId: 10,
            employeeId: 90,
            statusId: 2,
            statusName: "На рассмотрении"
        )

        XCTAssertFalse(defaultUser.canOpenFromAllTicketsList(ticket: assignedToSupportTicket))
        XCTAssertFalse(defaultUser.canOpenFromAllTicketsList(ticket: unassignedTicket))

        XCTAssertTrue(supportEmployee.canOpenFromAllTicketsList(ticket: assignedToSupportTicket))
        XCTAssertFalse(supportEmployee.canOpenFromAllTicketsList(ticket: unassignedTicket))
        XCTAssertFalse(supportEmployee.canOpenFromAllTicketsList(ticket: anotherEmployeeTicket))

        XCTAssertTrue(administrator.canOpenFromAllTicketsList(ticket: assignedToSupportTicket))
        XCTAssertTrue(administrator.canOpenFromAllTicketsList(ticket: unassignedTicket))
        XCTAssertTrue(administrator.canOpenFromAllTicketsList(ticket: anotherEmployeeTicket))
    }

    func test_initials_are_built_from_full_name_and_fallback_to_email() {
        let namedUser = AppTestingFixtures.makeTestingUser(
            id: 50,
            email: "named@example.com",
            firstName: "Иван",
            lastName: "Иванов",
            middleName: "Иванович",
            roleId: 1
        )

        let emailFallbackUser = AppUser(
            id: 51,
            email: "fallback@example.com",
            firstName: "",
            lastName: "",
            middleName: "",
            fullName: "",
            secondaryEmail: nil,
            roleId: 1,
            roleName: "Пользователь",
            departmentId: 1,
            departmentName: "ИТ отдел",
            requiresGoogleRegistrationCompletion: false
        )

        XCTAssertEqual(namedUser.initials, "ИИ")
        XCTAssertEqual(emailFallbackUser.initials, "F")
    }
}
