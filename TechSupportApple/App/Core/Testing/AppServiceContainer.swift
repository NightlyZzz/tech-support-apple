import Foundation

struct AppTestingConfiguration {
    let isUITestingEnabled: Bool
    let startsAuthorized: Bool
    let startsWithInvalidStoredToken: Bool
    let forcedRoleId: Int
    let opensForeignTicketDetails: Bool

    init(processInfo: ProcessInfo = .processInfo) {
        let arguments = Set(processInfo.arguments)

        isUITestingEnabled = arguments.contains("--ui-testing")
        startsAuthorized = arguments.contains("--ui-testing-start-authorized")
        startsWithInvalidStoredToken = arguments.contains("--ui-testing-start-invalid-session")
        opensForeignTicketDetails = arguments.contains("--ui-testing-open-foreign-ticket")

        if arguments.contains("--ui-testing-role-admin") {
            forcedRoleId = 3
        } else if arguments.contains("--ui-testing-role-support") {
            forcedRoleId = 2
        } else {
            forcedRoleId = 1
        }
    }
}

@MainActor
final class AppServiceContainer {
    static let shared = AppServiceContainer()

    let appEnvironment: AppEnvironment
    let apiClient: APIClient
    let authService: AuthService
    let accessTokenStore: AccessTokenStore
    let departmentLookupService: DepartmentLookupService
    let roleLookupService: RoleLookupService
    let ticketService: TicketService
    let userDirectoryService: UserDirectoryService

    private let testingConfiguration: AppTestingConfiguration

    private init() {
        let appEnvironment = AppEnvironment.default
        let testingConfiguration = AppTestingConfiguration()

        self.appEnvironment = appEnvironment
        self.testingConfiguration = testingConfiguration

        if testingConfiguration.isUITestingEnabled {
            apiClient = APIClient(appEnvironment: appEnvironment)
            authService = UITestingAuthService(configuration: testingConfiguration)
            accessTokenStore = UITestingAccessTokenStore(configuration: testingConfiguration)
            departmentLookupService = UITestingDepartmentLookupService()
            roleLookupService = UITestingRoleLookupService()
            ticketService = UITestingTicketService(configuration: testingConfiguration)
            userDirectoryService = UITestingUserDirectoryService(configuration: testingConfiguration)
        } else {
            let apiClient = APIClient(appEnvironment: appEnvironment)

            self.apiClient = apiClient
            authService = RemoteAuthService(
                apiClient: apiClient,
                appEnvironment: appEnvironment
            )
            accessTokenStore = KeychainAccessTokenStore(service: appEnvironment.keychainService)
            departmentLookupService = RemoteDepartmentLookupService(
                apiClient: apiClient,
                appEnvironment: appEnvironment
            )
            roleLookupService = RemoteRoleLookupService(
                apiClient: apiClient,
                appEnvironment: appEnvironment
            )
            ticketService = RemoteTicketService(
                apiClient: apiClient,
                appEnvironment: appEnvironment
            )
            userDirectoryService = RemoteUserDirectoryService(
                apiClient: apiClient,
                appEnvironment: appEnvironment
            )
        }
    }

    func makeRealtimeService() -> AppRealtimeService {
        if testingConfiguration.isUITestingEnabled {
            return UITestingRealtimeService()
        }

        return ReverbRealtimeService(appEnvironment: appEnvironment)
    }
}

@MainActor
private final class UITestingAuthService: AuthService {
    private let configuration: AppTestingConfiguration
    private let validAccessToken = "ui-test-token"
    private let invalidAccessToken = "ui-test-invalid-token"

    init(configuration: AppTestingConfiguration) {
        self.configuration = configuration
    }

    func login(
        email: String,
        password: String,
        deviceName: String
    ) async throws -> AppAuthResponse {
        let user = makeCurrentUser(email: normalizedEmail(email))

        return AppAuthResponse(
            message: "OK",
            tokenType: "Bearer",
            accessToken: validAccessToken,
            user: user
        )
    }

    func register(
        email: String,
        password: String,
        firstName: String,
        lastName: String,
        middleName: String,
        departmentId: Int,
        deviceName: String
    ) async throws -> AppAuthResponse {
        let user = AppTestingFixtures.makeTestingUser(
            email: normalizedEmail(email),
            firstName: normalizedValue(firstName),
            lastName: normalizedValue(lastName),
            middleName: normalizedValue(middleName),
            roleId: 1,
            departmentId: departmentId
        )

        return AppAuthResponse(
            message: "OK",
            tokenType: "Bearer",
            accessToken: validAccessToken,
            user: user
        )
    }

    func fetchCurrentUser(accessToken: String) async throws -> AppUser {
        if configuration.startsWithInvalidStoredToken && accessToken == invalidAccessToken {
            throw APIError.unauthorized("Сессия недействительна")
        }

        guard accessToken == validAccessToken else {
            throw APIError.unauthorized("Сессия недействительна")
        }

        return makeCurrentUser(email: "authorized@example.com")
    }

    func logout(accessToken: String) async throws {
    }

    private func makeCurrentUser(email: String) -> AppUser {
        AppTestingFixtures.makeTestingUser(
            id: currentUserId,
            email: email,
            roleId: configuration.forcedRoleId
        )
    }

    private var currentUserId: Int {
        switch configuration.forcedRoleId {
        case 2:
            return 200
        case 3:
            return 300
        default:
            return 100
        }
    }

    private func normalizedEmail(_ value: String) -> String {
        let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedValue.isEmpty ? "user@example.com" : trimmedValue
    }

    private func normalizedValue(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private final class UITestingAccessTokenStore: AccessTokenStore {
    private var accessToken: String?

    init(configuration: AppTestingConfiguration) {
        if configuration.startsAuthorized {
            accessToken = "ui-test-token"
        } else if configuration.startsWithInvalidStoredToken {
            accessToken = "ui-test-invalid-token"
        } else {
            accessToken = nil
        }
    }

    func saveAccessToken(_ accessToken: String) throws {
        self.accessToken = accessToken
    }

    func loadAccessToken() throws -> String? {
        accessToken
    }

    func clearAccessToken() throws {
        accessToken = nil
    }
}

@MainActor
private final class UITestingRealtimeService: AppRealtimeService {
    func subscribe(
        toPrivateChannel channelName: String,
        accessToken: String,
        onEvent: @escaping @MainActor @Sendable (String, String) -> Void
    ) async throws {
    }

    func disconnect() {
    }
}

private struct UITestingDepartmentLookupService: DepartmentLookupService {
    func fetchDepartments() async throws -> [AppDepartment] {
        AppTestingFixtures.departments
    }
}

private struct UITestingRoleLookupService: RoleLookupService {
    func fetchRoles(accessToken: String) async throws -> [AppRole] {
        AppTestingFixtures.roles
    }
}

@MainActor
private final class UITestingTicketService: TicketService {
    private let configuration: AppTestingConfiguration

    init(configuration: AppTestingConfiguration) {
        self.configuration = configuration
    }

    func fetchMyTickets(
        accessToken: String,
        page: Int,
        statusId: Int?
    ) async throws -> AppTicketCollection {
        let tickets = filteredTickets(for: page, statusId: statusId, scope: .my)
        return makeCollection(from: tickets, page: page)
    }

    func fetchAllTickets(
        accessToken: String,
        page: Int,
        statusId: Int?
    ) async throws -> AppTicketCollection {
        let tickets = filteredTickets(for: page, statusId: statusId, scope: .all)
        return makeCollection(from: tickets, page: page)
    }

    func fetchTicketTypes(accessToken: String) async throws -> [AppTicketType] {
        AppTestingFixtures.ticketTypes
    }

    func fetchTicketStatuses(accessToken: String) async throws -> [AppTicketStatus] {
        AppTestingFixtures.ticketStatuses
    }

    func createTicket(
        description: String,
        contactPhone: String,
        ticketTypeId: Int,
        accessToken: String
    ) async throws -> AppTicket {
        let type = AppTestingFixtures.ticketTypes.first(where: { $0.id == ticketTypeId }) ?? AppTestingFixtures.defaultTicketType

        return AppTestingFixtures.makeTestingTicket(
            id: 1001,
            description: description,
            contactPhone: contactPhone,
            senderId: currentUserId,
            employeeId: nil,
            typeId: type.id,
            typeName: type.name,
            statusId: 1,
            statusName: "Не рассмотрен",
            senderName: currentUserName,
            employeeName: nil
        )
    }

    func assignTicketToEmployee(
        ticketId: Int,
        employeeId: Int,
        accessToken: String
    ) async throws -> AppTicket {
        AppTestingFixtures.makeTestingTicket(
            id: ticketId,
            senderId: 100,
            employeeId: employeeId,
            statusId: 2,
            statusName: "На рассмотрении",
            senderName: "Пользователь Тест",
            employeeName: "Сотрудник Тест"
        )
    }

    func updateTicketStatus(
        ticketId: Int,
        statusId: Int,
        accessToken: String
    ) async throws -> AppTicket {
        let statusName = AppTestingFixtures.ticketStatuses.first(where: { $0.id == statusId })?.name ?? "Статус"

        return AppTestingFixtures.makeTestingTicket(
            id: ticketId,
            senderId: 100,
            employeeId: configuration.forcedRoleId == 1 ? nil : currentUserId,
            statusId: statusId,
            statusName: statusName,
            senderName: "Пользователь Тест",
            employeeName: configuration.forcedRoleId == 1 ? nil : currentUserName
        )
    }

    func fetchLogs(ticketId: Int, accessToken: String) async throws -> [AppTicketLog] {
        [
            AppTicketLog(
                id: 1,
                message: "Здравствуйте. Опишите проблему подробнее.",
                ticketId: ticketId,
                senderId: nil,
                employeeId: 200,
                createdAt: "2026-04-21T12:00:00.000000Z",
                senderName: nil,
                employeeName: "Сотрудник Тест",
                authorName: "Сотрудник Тест",
                isEmployeeMessage: true
            ),
            AppTicketLog(
                id: 2,
                message: "Проблема воспроизводится постоянно.",
                ticketId: ticketId,
                senderId: 100,
                employeeId: nil,
                createdAt: "2026-04-21T12:10:00.000000Z",
                senderName: "Пользователь Тест",
                employeeName: nil,
                authorName: "Пользователь Тест",
                isEmployeeMessage: false
            )
        ]
    }

    func sendLog(ticketId: Int, message: String, accessToken: String) async throws -> AppTicketLog {
        AppTicketLog(
            id: Int.random(in: 1000...9999),
            message: message,
            ticketId: ticketId,
            senderId: configuration.forcedRoleId == 1 ? currentUserId : nil,
            employeeId: configuration.forcedRoleId == 1 ? nil : currentUserId,
            createdAt: "2026-04-21T12:15:00.000000Z",
            senderName: configuration.forcedRoleId == 1 ? currentUserName : nil,
            employeeName: configuration.forcedRoleId == 1 ? nil : currentUserName,
            authorName: currentUserName,
            isEmployeeMessage: configuration.forcedRoleId != 1
        )
    }

    private var currentUserId: Int {
        switch configuration.forcedRoleId {
        case 2:
            return 200
        case 3:
            return 300
        default:
            return 100
        }
    }

    private var currentUserName: String {
        switch configuration.forcedRoleId {
        case 2:
            return "Сотрудник Тест"
        case 3:
            return "Администратор Тест"
        default:
            return "Пользователь Тест"
        }
    }

    private func filteredTickets(
        for page: Int,
        statusId: Int?,
        scope: TicketScope
    ) -> [AppTicket] {
        let allTickets = scope == .my ? myTickets : queueTickets

        guard let statusId, statusId > 0 else {
            return allTickets
        }

        return allTickets.filter { $0.statusId == statusId }
    }

    private var myTickets: [AppTicket] {
        [
            AppTestingFixtures.makeTestingTicket(
                id: 901,
                description: "Нужна помощь с настройкой программы",
                senderId: currentUserId,
                employeeId: configuration.forcedRoleId == 1 ? nil : 200,
                statusId: 1,
                statusName: "Не рассмотрен",
                senderName: currentUserName,
                employeeName: configuration.forcedRoleId == 1 ? nil : "Сотрудник Тест"
            ),
            AppTestingFixtures.makeTestingTicket(
                id: 902,
                description: "Не приходит письмо на почту",
                senderId: currentUserId,
                employeeId: 200,
                statusId: 2,
                statusName: "На рассмотрении",
                senderName: currentUserName,
                employeeName: "Сотрудник Тест"
            )
        ]
    }

    private var queueTickets: [AppTicket] {
        [
            AppTestingFixtures.makeTestingTicket(
                id: 903,
                description: "Нужно установить программу",
                senderId: 100,
                employeeId: nil,
                statusId: 1,
                statusName: "Не рассмотрен",
                senderName: "Пользователь Тест",
                employeeName: nil
            ),
            AppTestingFixtures.makeTestingTicket(
                id: 904,
                description: "Проблема с доступом в систему",
                senderId: 101,
                employeeId: 200,
                statusId: 2,
                statusName: "На рассмотрении",
                senderName: "Другой пользователь",
                employeeName: "Сотрудник Тест"
            )
        ]
    }

    private func makeCollection(
        from tickets: [AppTicket],
        page: Int
    ) -> AppTicketCollection {
        AppTicketCollection(
            data: tickets,
            meta: AppTicketCollectionMeta(
                currentPage: max(page, 1),
                lastPage: 1,
                perPage: tickets.count,
                total: tickets.count
            )
        )
    }

    private enum TicketScope {
        case my
        case all
    }
}

@MainActor
private final class UITestingUserDirectoryService: UserDirectoryService {
    private let configuration: AppTestingConfiguration

    init(configuration: AppTestingConfiguration) {
        self.configuration = configuration
    }

    func fetchUsers(
        accessToken: String,
        page: Int,
        searchQuery: String?
    ) async throws -> AppUserCollection {
        let normalizedSearchQuery = searchQuery?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let allUsers = testingUsers.filter { user in
            guard let normalizedSearchQuery, !normalizedSearchQuery.isEmpty else {
                return true
            }

            return user.fullName.lowercased().contains(normalizedSearchQuery)
                || user.email.lowercased().contains(normalizedSearchQuery)
        }

        return AppUserCollection(
            data: allUsers,
            meta: AppUserCollectionMeta(
                currentPage: max(page, 1),
                lastPage: 1,
                perPage: allUsers.count,
                total: allUsers.count
            )
        )
    }

    func fetchUser(userId: Int, accessToken: String) async throws -> AppUser {
        testingUsers.first(where: { $0.id == userId }) ?? AppTestingFixtures.makeTestingUser(
            id: userId,
            email: "user\(userId)@example.com",
            roleId: 1
        )
    }

    func updateCurrentUser(payload: AppUserUpdatePayload, accessToken: String) async throws {
    }

    func updateUser(userId: Int, payload: AppUserUpdatePayload, accessToken: String) async throws {
    }

    func deleteCurrentUser(accessToken: String) async throws {
    }

    func deleteUser(userId: Int, accessToken: String) async throws {
    }

    private var testingUsers: [AppUser] {
        [
            AppTestingFixtures.makeTestingUser(
                id: 100,
                email: "user@example.com",
                firstName: "Иван",
                lastName: "Иванов",
                middleName: "Иванович",
                roleId: 1,
                departmentId: 1
            ),
            AppTestingFixtures.makeTestingUser(
                id: 200,
                email: "support@example.com",
                firstName: "Петр",
                lastName: "Петров",
                middleName: "Петрович",
                roleId: 2,
                departmentId: 1
            ),
            AppTestingFixtures.makeTestingUser(
                id: 300,
                email: "admin@example.com",
                firstName: "Алексей",
                lastName: "Смирнов",
                middleName: "Сергеевич",
                roleId: 3,
                departmentId: 2
            ),
            AppTestingFixtures.makeTestingUser(
                id: currentUserId,
                email: currentUserEmail,
                firstName: currentUserFirstName,
                lastName: currentUserLastName,
                middleName: "Системный",
                roleId: configuration.forcedRoleId,
                departmentId: 1
            )
        ]
    }

    private var currentUserId: Int {
        switch configuration.forcedRoleId {
        case 2:
            return 200
        case 3:
            return 300
        default:
            return 100
        }
    }

    private var currentUserEmail: String {
        switch configuration.forcedRoleId {
        case 2:
            return "support@example.com"
        case 3:
            return "admin@example.com"
        default:
            return "user@example.com"
        }
    }

    private var currentUserFirstName: String {
        switch configuration.forcedRoleId {
        case 2:
            return "Сотрудник"
        case 3:
            return "Админ"
        default:
            return "Пользователь"
        }
    }

    private var currentUserLastName: String {
        switch configuration.forcedRoleId {
        case 2:
            return "Тестовый"
        case 3:
            return "Тестовый"
        default:
            return "Тестовый"
        }
    }
}
