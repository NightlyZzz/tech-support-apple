import XCTest
@testable import TechSupportApple

@MainActor
final class AuthViewModelTests: XCTestCase {
    func test_handle_mode_change_loads_departments_for_registration_once() async {
        let departmentLookupService = MockDepartmentLookupService()
        departmentLookupService.departments = [
            makeDepartment(id: 10, name: "Первый отдел"),
            makeDepartment(id: 20, name: "Второй отдел")
        ]

        let viewModel = AuthViewModel(
            departmentLookupService: departmentLookupService,
            deviceName: "Test Device"
        )

        viewModel.authMode = .register
        await viewModel.handleModeChange()
        await viewModel.handleModeChange()

        XCTAssertEqual(viewModel.departments.count, 2)
        XCTAssertEqual(viewModel.selectedDepartmentId, 10)
        XCTAssertEqual(departmentLookupService.fetchDepartmentsCallCount, 1)
        XCTAssertNil(viewModel.errorMessage)
    }

    func test_handle_mode_change_does_not_load_departments_for_login() async {
        let departmentLookupService = MockDepartmentLookupService()
        let viewModel = AuthViewModel(
            departmentLookupService: departmentLookupService,
            deviceName: "Test Device"
        )

        viewModel.authMode = .login
        await viewModel.handleModeChange()

        XCTAssertTrue(viewModel.departments.isEmpty)
        XCTAssertNil(viewModel.selectedDepartmentId)
        XCTAssertEqual(departmentLookupService.fetchDepartmentsCallCount, 0)
    }

    func test_submit_login_authorizes_session_store() async {
        let departmentLookupService = MockDepartmentLookupService()
        let viewModel = AuthViewModel(
            departmentLookupService: departmentLookupService,
            deviceName: "Test Device"
        )
        viewModel.authMode = .login
        viewModel.email = " user@example.com "
        viewModel.password = "password"

        let authService = MockAuthService()
        let accessTokenStore = MockAccessTokenStore()
        let realtimeService = MockRealtimeService()

        let sessionStore = AppSessionStore(
            authService: authService,
            accessTokenStore: accessTokenStore,
            realtimeService: realtimeService
        )

        await viewModel.submit(using: sessionStore)

        XCTAssertEqual(sessionStore.sessionState, .authorized)
        XCTAssertEqual(authService.loginCalls.first?.email, "user@example.com")
        XCTAssertEqual(sessionStore.accessToken, "test-token")
        XCTAssertNil(viewModel.errorMessage)
    }

    func test_submit_registration_shows_error_when_department_is_missing() async {
        let departmentLookupService = MockDepartmentLookupService()
        let viewModel = AuthViewModel(
            departmentLookupService: departmentLookupService,
            deviceName: "Test Device"
        )
        viewModel.authMode = .register
        viewModel.email = "new@example.com"
        viewModel.password = "password"
        viewModel.firstName = "Иван"
        viewModel.lastName = "Иванов"
        viewModel.middleName = "Иванович"
        viewModel.selectedDepartmentId = nil

        let authService = MockAuthService()
        let accessTokenStore = MockAccessTokenStore()
        let realtimeService = MockRealtimeService()

        let sessionStore = AppSessionStore(
            authService: authService,
            accessTokenStore: accessTokenStore,
            realtimeService: realtimeService
        )

        await viewModel.submit(using: sessionStore)

        XCTAssertEqual(viewModel.errorMessage, APIError.invalidDepartmentIdentifier.localizedDescription)
        XCTAssertTrue(authService.registerCalls.isEmpty)
        XCTAssertEqual(sessionStore.sessionState, .loading)
    }
}
