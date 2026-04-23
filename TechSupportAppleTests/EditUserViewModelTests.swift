import XCTest
@testable import TechSupportApple

@MainActor
final class EditUserViewModelTests: XCTestCase {
    func test_load_if_needed_populates_screen_data() async {
        let userService = MockUserDirectoryService()
        userService.fetchUserResult = makeUser(
            id: 12,
            email: "petr@example.com",
            firstName: "Петр",
            lastName: "Петров",
            middleName: "Петрович",
            roleId: 2,
            roleName: "Сотрудник",
            departmentId: 2,
            departmentName: "Поддержка"
        )

        let departmentService = MockDepartmentLookupService()
        departmentService.departments = [
            makeDepartment(id: 2, name: "Поддержка")
        ]

        let roleService = MockRoleLookupService()
        roleService.roles = [
            makeRole(id: 2, name: "Сотрудник")
        ]

        let viewModel = EditUserViewModel(
            userId: 12,
            userDirectoryService: userService,
            departmentLookupService: departmentService,
            roleLookupService: roleService,
            realtimeService: MockRealtimeService()
        )

        await viewModel.loadIfNeeded(accessToken: "token")

        XCTAssertEqual(viewModel.firstName, "Петр")
        XCTAssertEqual(viewModel.lastName, "Петров")
        XCTAssertEqual(viewModel.middleName, "Петрович")
        XCTAssertEqual(viewModel.email, "petr@example.com")
        XCTAssertEqual(viewModel.selectedDepartmentId, 2)
        XCTAssertEqual(viewModel.selectedRoleId, 2)
        XCTAssertFalse(viewModel.hasChanges)
    }

    func test_save_changes_updates_user_and_resets_dirty_state() async {
        let userService = MockUserDirectoryService()
        userService.fetchUserResult = makeUser(id: 21)
        userService.updatedUserAfterSave = makeUser(
            id: 21,
            email: "alexey@example.com",
            firstName: "Алексей",
            lastName: "Иванов",
            middleName: "Сергеевич"
        )

        let viewModel = EditUserViewModel(
            userId: 21,
            userDirectoryService: userService,
            departmentLookupService: MockDepartmentLookupService(),
            roleLookupService: MockRoleLookupService(),
            realtimeService: MockRealtimeService()
        )

        await viewModel.loadIfNeeded(accessToken: "token")

        viewModel.firstName = "Алексей"
        viewModel.email = "alexey@example.com"

        await viewModel.saveChanges(accessToken: "token")

        XCTAssertEqual(userService.updateUserCall?.userId, 21)
        XCTAssertEqual(viewModel.firstName, "Алексей")
        XCTAssertEqual(viewModel.email, "alexey@example.com")
        XCTAssertFalse(viewModel.hasChanges)
    }

    func test_delete_user_returns_true_on_success() async {
        let userService = MockUserDirectoryService()

        let viewModel = EditUserViewModel(
            userId: 50,
            userDirectoryService: userService,
            departmentLookupService: MockDepartmentLookupService(),
            roleLookupService: MockRoleLookupService(),
            realtimeService: MockRealtimeService()
        )

        let isDeleted = await viewModel.deleteUser(accessToken: "token")

        XCTAssertTrue(isDeleted)
        XCTAssertEqual(userService.deleteUserCall?.userId, 50)
        XCTAssertEqual(userService.deleteUserCall?.accessToken, "token")
    }
}
