import XCTest
@testable import TechSupportApple

@MainActor
final class AppSessionStoreTests: XCTestCase {
    func test_login_authorizes_and_persists_access_token() async throws {
        let authService = MockAuthService()
        let accessTokenStore = MockAccessTokenStore()
        let realtimeService = MockRealtimeService()

        let sessionStore = AppSessionStore(
            authService: authService,
            accessTokenStore: accessTokenStore,
            realtimeService: realtimeService
        )

        try await sessionStore.login(
            email: "user@example.com",
            password: "password",
            deviceName: "Mac"
        )

        XCTAssertEqual(sessionStore.sessionState, .authorized)
        XCTAssertEqual(sessionStore.accessToken, "test-token")
        XCTAssertEqual(sessionStore.currentUser?.email, "user@example.com")
        XCTAssertEqual(accessTokenStore.storedAccessToken, "test-token")
        XCTAssertEqual(authService.loginCalls.count, 1)
        XCTAssertEqual(realtimeService.subscribedChannels, ["App.Models.User.1"])
    }

    func test_register_authorizes_and_persists_access_token() async throws {
        let authService = MockAuthService()
        let accessTokenStore = MockAccessTokenStore()
        let realtimeService = MockRealtimeService()

        let sessionStore = AppSessionStore(
            authService: authService,
            accessTokenStore: accessTokenStore,
            realtimeService: realtimeService
        )

        try await sessionStore.register(
            email: "new@example.com",
            password: "password",
            firstName: "Иван",
            lastName: "Иванов",
            middleName: "Иванович",
            departmentId: 2,
            deviceName: "Mac"
        )

        XCTAssertEqual(sessionStore.sessionState, .authorized)
        XCTAssertEqual(sessionStore.accessToken, "test-token")
        XCTAssertEqual(sessionStore.currentUser?.email, "user@example.com")
        XCTAssertEqual(accessTokenStore.storedAccessToken, "test-token")
        XCTAssertEqual(authService.registerCalls.count, 1)
        XCTAssertEqual(authService.registerCalls.first?.departmentId, 2)
    }

    func test_bootstrap_with_invalid_stored_token_clears_session() async {
        let authService = MockAuthService()
        authService.fetchCurrentUserError = APIError.unauthorized("Unauthorized")

        let accessTokenStore = MockAccessTokenStore()
        accessTokenStore.storedAccessToken = "expired-token"

        let realtimeService = MockRealtimeService()

        let sessionStore = AppSessionStore(
            authService: authService,
            accessTokenStore: accessTokenStore,
            realtimeService: realtimeService
        )

        await sessionStore.bootstrap()

        XCTAssertEqual(sessionStore.sessionState, .unauthorized)
        XCTAssertNil(sessionStore.currentUser)
        XCTAssertNil(sessionStore.accessToken)
        XCTAssertNil(accessTokenStore.storedAccessToken)
        XCTAssertEqual(accessTokenStore.clearCallCount, 1)
        XCTAssertEqual(authService.fetchCurrentUserCalls, ["expired-token"])
    }

    func test_logout_clears_session_and_access_token() async throws {
        let authService = MockAuthService()
        let accessTokenStore = MockAccessTokenStore()
        let realtimeService = MockRealtimeService()

        let sessionStore = AppSessionStore(
            authService: authService,
            accessTokenStore: accessTokenStore,
            realtimeService: realtimeService
        )

        try await sessionStore.login(
            email: "user@example.com",
            password: "password",
            deviceName: "Mac"
        )

        await sessionStore.logout()

        XCTAssertEqual(sessionStore.sessionState, .unauthorized)
        XCTAssertNil(sessionStore.currentUser)
        XCTAssertNil(sessionStore.accessToken)
        XCTAssertNil(accessTokenStore.storedAccessToken)
        XCTAssertEqual(accessTokenStore.clearCallCount, 1)
        XCTAssertEqual(authService.logoutCalls, ["test-token"])
        XCTAssertGreaterThanOrEqual(realtimeService.disconnectCallCount, 1)
    }

    func test_session_invalidation_notification_forces_logout() async throws {
        let authService = MockAuthService()
        let accessTokenStore = MockAccessTokenStore()
        let realtimeService = MockRealtimeService()

        let sessionStore = AppSessionStore(
            authService: authService,
            accessTokenStore: accessTokenStore,
            realtimeService: realtimeService
        )

        try await sessionStore.login(
            email: "user@example.com",
            password: "password",
            deviceName: "Mac"
        )

        AppSessionInvalidationCenter.shared.notifySessionExpired(message: "Сессия истекла")
        try? await Task.sleep(nanoseconds: 200_000_000)

        XCTAssertEqual(sessionStore.sessionState, .unauthorized)
        XCTAssertNil(sessionStore.currentUser)
        XCTAssertNil(sessionStore.accessToken)
    }
}
