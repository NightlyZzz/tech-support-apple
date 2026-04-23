import Foundation
import Combine

@MainActor
final class AppSessionStore: ObservableObject {
    @Published private(set) var sessionState: AppSessionState = .loading
    @Published private(set) var currentUser: AppUser?
    @Published private(set) var accessToken: String?
    @Published private(set) var hasBootstrapped = false
    @Published private(set) var ticketsRefreshToken = 0

    private let authService: AuthService
    private let accessTokenStore: AccessTokenStore
    private let realtimeService: AppRealtimeService

    private var subscribedUserId: Int?
    private var isUserRealtimeConnected = false
    private var cancellables = Set<AnyCancellable>()

    init(
        authService: AuthService,
        accessTokenStore: AccessTokenStore,
        realtimeService: AppRealtimeService? = nil
    ) {
        let serviceContainer = AppServiceContainer.shared

        self.authService = authService
        self.accessTokenStore = accessTokenStore
        self.realtimeService = realtimeService ?? serviceContainer.makeRealtimeService()

        observeSessionInvalidation()
    }

    func bootstrap() async {
        guard !hasBootstrapped else {
            return
        }

        hasBootstrapped = true
        sessionState = .loading

        if isUITesting {
            await bootstrapForUITesting()
            return
        }

        do {
            let storedAccessToken = try accessTokenStore.loadAccessToken()

            guard let storedAccessToken, !storedAccessToken.isEmpty else {
                clearSessionState()
                return
            }

            let user = try await authService.fetchCurrentUser(accessToken: storedAccessToken)

            accessToken = storedAccessToken
            currentUser = user
            sessionState = .authorized

            await connectCurrentUserRealtimeIfNeeded()
        } catch {
            try? accessTokenStore.clearAccessToken()
            clearSessionState()
        }
    }

    func login(
        email: String,
        password: String,
        deviceName: String
    ) async throws {
        if isUITesting {
            try authorizeTestingUser(
                email: email,
                firstName: "Тест",
                lastName: "Пользователь",
                middleName: "Системный",
                roleId: 1,
                departmentId: 1
            )
            return
        }

        let response = try await authService.login(
            email: email,
            password: password,
            deviceName: deviceName
        )

        try await applyAuthenticationResponse(response)
    }

    func register(
        email: String,
        password: String,
        firstName: String,
        lastName: String,
        middleName: String,
        departmentId: Int,
        deviceName: String
    ) async throws {
        if isUITesting {
            try authorizeTestingUser(
                email: email,
                firstName: firstName,
                lastName: lastName,
                middleName: middleName,
                roleId: 1,
                departmentId: departmentId
            )
            return
        }

        let response = try await authService.register(
            email: email,
            password: password,
            firstName: firstName,
            lastName: lastName,
            middleName: middleName,
            departmentId: departmentId,
            deviceName: deviceName
        )

        try await applyAuthenticationResponse(response)
    }

    func refreshCurrentUser() async throws {
        guard let accessToken, !accessToken.isEmpty else {
            throw APIError.missingAuthenticationData
        }

        if isUITesting {
            currentUser = testingUserFromLaunchArguments()
            sessionState = .authorized
            return
        }

        let user = try await authService.fetchCurrentUser(accessToken: accessToken)

        currentUser = user
        sessionState = .authorized

        await connectCurrentUserRealtimeIfNeeded()
    }

    func logout() async {
        if isUITesting {
            try? accessTokenStore.clearAccessToken()
            clearSessionState()
            return
        }

        if let accessToken, !accessToken.isEmpty {
            try? await authService.logout(accessToken: accessToken)
        }

        try? accessTokenStore.clearAccessToken()
        clearSessionState()
    }

    func forceLogoutDueToExpiredSession(message: String?) async {
        try? accessTokenStore.clearAccessToken()
        clearSessionState()

        AppToastCenter.shared.show(
            title: "Сессия завершена",
            message: normalizedExpirationMessage(message),
            style: .error
        )
    }

    func notifyTicketsChanged() {
        ticketsRefreshToken += 1
    }

    private func applyAuthenticationResponse(_ response: AppAuthResponse) async throws {
        guard
            let accessToken = response.accessToken,
            !accessToken.isEmpty,
            let user = response.user
        else {
            throw APIError.missingAuthenticationData
        }

        try accessTokenStore.saveAccessToken(accessToken)

        self.accessToken = accessToken
        self.currentUser = user
        self.sessionState = .authorized

        await connectCurrentUserRealtimeIfNeeded()
    }

    private func connectCurrentUserRealtimeIfNeeded() async {
        if isUITesting {
            return
        }

        guard let accessToken, !accessToken.isEmpty else {
            return
        }

        guard let currentUser else {
            return
        }

        guard subscribedUserId != currentUser.id || !isUserRealtimeConnected else {
            return
        }

        realtimeService.disconnect()
        isUserRealtimeConnected = false
        subscribedUserId = nil

        do {
            try await realtimeService.subscribe(
                toPrivateChannel: "App.Models.User.\(currentUser.id)",
                accessToken: accessToken
            ) { [weak self] eventName, _ in
                self?.handleCurrentUserRealtimeEvent(eventName: eventName)
            }

            subscribedUserId = currentUser.id
            isUserRealtimeConnected = true
        } catch {
            isUserRealtimeConnected = false
            subscribedUserId = nil
        }
    }

    private func handleCurrentUserRealtimeEvent(eventName: String) {
        switch eventName {
        case "user.updated":
            Task { [weak self] in
                await self?.handleCurrentUserUpdated()
            }
        case "user.deleted":
            Task { [weak self] in
                await self?.handleCurrentUserDeleted()
            }
        default:
            break
        }
    }

    private func handleCurrentUserUpdated() async {
        let previousUser = currentUser

        do {
            try await refreshCurrentUser()

            guard let updatedUser = currentUser else {
                return
            }

            if previousUser?.roleId != updatedUser.roleId {
                AppToastCenter.shared.show(
                    title: "Доступ обновлен",
                    message: "Ваша роль была изменена. Доступные разделы обновлены автоматически.",
                    style: .info
                )
            }
        } catch {
            handleSessionInvalidation(
                title: "Сессия завершена",
                message: "Ваша учетная запись больше недоступна в приложении."
            )
        }
    }

    private func handleCurrentUserDeleted() async {
        handleSessionInvalidation(
            title: "Аккаунт удален",
            message: "Ваша учетная запись была удалена. Выполнен выход из приложения."
        )
    }

    private func handleSessionInvalidation(
        title: String,
        message: String
    ) {
        try? accessTokenStore.clearAccessToken()
        clearSessionState()

        AppToastCenter.shared.show(
            title: title,
            message: message,
            style: .error
        )
    }

    private func clearSessionState() {
        realtimeService.disconnect()
        isUserRealtimeConnected = false
        subscribedUserId = nil
        accessToken = nil
        currentUser = nil
        sessionState = .unauthorized
    }

    private func observeSessionInvalidation() {
        NotificationCenter.default.publisher(
            for: AppSessionInvalidationCenter.notificationName
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] notification in
            guard let self else {
                return
            }

            let message = notification.userInfo?["message"] as? String

            Task {
                await self.forceLogoutDueToExpiredSession(message: message)
            }
        }
        .store(in: &cancellables)
    }

    private func normalizedExpirationMessage(_ message: String?) -> String {
        let trimmedMessage = message?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

        if trimmedMessage.isEmpty {
            return "Срок действия вашей сессии истек. Выполните вход заново."
        }

        return trimmedMessage
    }

    private var launchArguments: [String] {
        ProcessInfo.processInfo.arguments
    }

    private var isUITesting: Bool {
        launchArguments.contains("--ui-testing")
    }

    private var startsAuthorizedForUITesting: Bool {
        launchArguments.contains("--ui-testing-start-authorized")
    }

    private var startsInvalidSessionForUITesting: Bool {
        launchArguments.contains("--ui-testing-start-invalid-session")
    }

    private func bootstrapForUITesting() async {
        try? accessTokenStore.clearAccessToken()

        if startsInvalidSessionForUITesting {
            clearSessionState()
            return
        }

        if startsAuthorizedForUITesting {
            let user = testingUserFromLaunchArguments()
            let token = "ui-testing-token-\(user.roleId ?? 0)-\(user.id)"

            try? accessTokenStore.saveAccessToken(token)

            accessToken = token
            currentUser = user
            sessionState = .authorized
            return
        }

        clearSessionState()
    }

    private func authorizeTestingUser(
        email: String,
        firstName: String,
        lastName: String,
        middleName: String,
        roleId: Int,
        departmentId: Int
    ) throws {
        let user = AppTestingFixtures.makeTestingUser(
            id: testingUserIdentifier(for: roleId),
            email: email,
            firstName: firstName,
            lastName: lastName,
            middleName: middleName,
            roleId: roleId,
            departmentId: departmentId
        )

        let token = "ui-testing-token-\(roleId)-\(user.id)"

        try accessTokenStore.saveAccessToken(token)

        accessToken = token
        currentUser = user
        sessionState = .authorized
    }

    private func testingUserFromLaunchArguments() -> AppUser {
        if launchArguments.contains("--ui-testing-role-admin") {
            return AppTestingFixtures.makeTestingUser(
                id: 300,
                email: "admin@example.com",
                firstName: "Админ",
                lastName: "Тестовый",
                middleName: "Системный",
                roleId: 3,
                departmentId: 1
            )
        }

        if launchArguments.contains("--ui-testing-role-support") {
            return AppTestingFixtures.makeTestingUser(
                id: 200,
                email: "support@example.com",
                firstName: "Сотрудник",
                lastName: "Тестовый",
                middleName: "Системный",
                roleId: 2,
                departmentId: 1
            )
        }

        return AppTestingFixtures.makeTestingUser(
            id: 100,
            email: "user@example.com",
            firstName: "Пользователь",
            lastName: "Тестовый",
            middleName: "Системный",
            roleId: 1,
            departmentId: 1
        )
    }

    private func testingUserIdentifier(for roleId: Int) -> Int {
        switch roleId {
        case 2:
            return 200
        case 3:
            return 300
        default:
            return 100
        }
    }
}
