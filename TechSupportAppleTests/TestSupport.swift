import Foundation
@testable import TechSupportApple

struct TicketFetchCall: Equatable {
    let accessToken: String
    let page: Int
    let statusId: Int?
}

struct UserFetchCall: Equatable {
    let accessToken: String
    let page: Int
    let searchQuery: String?
}

struct AuthLoginCall: Equatable {
    let email: String
    let password: String
    let deviceName: String
}

struct AuthRegisterCall: Equatable {
    let email: String
    let password: String
    let firstName: String
    let lastName: String
    let middleName: String
    let departmentId: Int
    let deviceName: String
}

@MainActor
final class MockRealtimeService: AppRealtimeService {
    private(set) var subscribedChannels: [String] = []
    private(set) var disconnectCallCount = 0

    func subscribe(
        toPrivateChannel channelName: String,
        accessToken: String,
        onEvent: @escaping @MainActor @Sendable (String, String) -> Void
    ) async throws {
        subscribedChannels.append(channelName)
    }

    func disconnect() {
        disconnectCallCount += 1
    }
}

final class MockAccessTokenStore: AccessTokenStore {
    var storedAccessToken: String?
    var loadError: Error?
    var saveError: Error?
    var clearError: Error?

    private(set) var savedAccessTokens: [String] = []
    private(set) var clearCallCount = 0

    func saveAccessToken(_ accessToken: String) throws {
        if let saveError {
            throw saveError
        }

        storedAccessToken = accessToken
        savedAccessTokens.append(accessToken)
    }

    func loadAccessToken() throws -> String? {
        if let loadError {
            throw loadError
        }

        return storedAccessToken
    }

    func clearAccessToken() throws {
        if let clearError {
            throw clearError
        }

        clearCallCount += 1
        storedAccessToken = nil
    }
}

@MainActor
final class MockAuthService: AuthService {
    var loginResult = makeAuthResponse()
    var registerResult = makeAuthResponse()
    var fetchCurrentUserResult = makeUser()
    var loginError: Error?
    var registerError: Error?
    var fetchCurrentUserError: Error?
    var logoutError: Error?

    private(set) var loginCalls: [AuthLoginCall] = []
    private(set) var registerCalls: [AuthRegisterCall] = []
    private(set) var fetchCurrentUserCalls: [String] = []
    private(set) var logoutCalls: [String] = []

    func login(
        email: String,
        password: String,
        deviceName: String
    ) async throws -> AppAuthResponse {
        loginCalls.append(
            AuthLoginCall(
                email: email,
                password: password,
                deviceName: deviceName
            )
        )

        if let loginError {
            throw loginError
        }

        return loginResult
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
        registerCalls.append(
            AuthRegisterCall(
                email: email,
                password: password,
                firstName: firstName,
                lastName: lastName,
                middleName: middleName,
                departmentId: departmentId,
                deviceName: deviceName
            )
        )

        if let registerError {
            throw registerError
        }

        return registerResult
    }

    func fetchCurrentUser(accessToken: String) async throws -> AppUser {
        fetchCurrentUserCalls.append(accessToken)

        if let fetchCurrentUserError {
            throw fetchCurrentUserError
        }

        return fetchCurrentUserResult
    }

    func logout(accessToken: String) async throws {
        logoutCalls.append(accessToken)

        if let logoutError {
            throw logoutError
        }
    }
}

@MainActor
final class MockTicketService: TicketService {
    var fetchMyTicketsHandler: ((String, Int, Int?) async throws -> AppTicketCollection)?
    var fetchAllTicketsHandler: ((String, Int, Int?) async throws -> AppTicketCollection)?
    var fetchTicketTypesResult: [AppTicketType] = [makeTicketType()]
    var fetchTicketStatusesResult: [AppTicketStatus] = [makeStatus()]
    var createTicketResult = makeTicket()
    var updateTicketStatusResult = makeTicket(statusId: 2, statusName: "На рассмотрении")
    var assignTicketToEmployeeResult = makeTicket(employeeId: 77, employeeName: "Сотрудник Тест")
    var fetchLogsResult: [AppTicketLog] = []
    var sendLogResult = makeLog()

    private(set) var fetchMyTicketsCalls: [TicketFetchCall] = []
    private(set) var fetchAllTicketsCalls: [TicketFetchCall] = []
    private(set) var createTicketCall: (description: String, contactPhone: String, ticketTypeId: Int, accessToken: String)?
    private(set) var assignTicketCall: (ticketId: Int, employeeId: Int, accessToken: String)?
    private(set) var updateStatusCall: (ticketId: Int, statusId: Int, accessToken: String)?
    private(set) var fetchLogsCall: (ticketId: Int, accessToken: String)?
    private(set) var sendLogCall: (ticketId: Int, message: String, accessToken: String)?

    func fetchMyTickets(
        accessToken: String,
        page: Int,
        statusId: Int?
    ) async throws -> AppTicketCollection {
        fetchMyTicketsCalls.append(
            TicketFetchCall(
                accessToken: accessToken,
                page: page,
                statusId: statusId
            )
        )

        if let fetchMyTicketsHandler {
            return try await fetchMyTicketsHandler(accessToken, page, statusId)
        }

        return makeTicketCollection()
    }

    func fetchAllTickets(
        accessToken: String,
        page: Int,
        statusId: Int?
    ) async throws -> AppTicketCollection {
        fetchAllTicketsCalls.append(
            TicketFetchCall(
                accessToken: accessToken,
                page: page,
                statusId: statusId
            )
        )

        if let fetchAllTicketsHandler {
            return try await fetchAllTicketsHandler(accessToken, page, statusId)
        }

        return makeTicketCollection()
    }

    func fetchTicketTypes(accessToken: String) async throws -> [AppTicketType] {
        fetchTicketTypesResult
    }

    func fetchTicketStatuses(accessToken: String) async throws -> [AppTicketStatus] {
        fetchTicketStatusesResult
    }

    func createTicket(
        description: String,
        contactPhone: String,
        ticketTypeId: Int,
        accessToken: String
    ) async throws -> AppTicket {
        createTicketCall = (description, contactPhone, ticketTypeId, accessToken)
        return createTicketResult
    }

    func assignTicketToEmployee(
        ticketId: Int,
        employeeId: Int,
        accessToken: String
    ) async throws -> AppTicket {
        assignTicketCall = (ticketId, employeeId, accessToken)
        return assignTicketToEmployeeResult
    }

    func updateTicketStatus(
        ticketId: Int,
        statusId: Int,
        accessToken: String
    ) async throws -> AppTicket {
        updateStatusCall = (ticketId, statusId, accessToken)
        return updateTicketStatusResult
    }

    func fetchLogs(ticketId: Int, accessToken: String) async throws -> [AppTicketLog] {
        fetchLogsCall = (ticketId, accessToken)
        return fetchLogsResult
    }

    func sendLog(ticketId: Int, message: String, accessToken: String) async throws -> AppTicketLog {
        sendLogCall = (ticketId, message, accessToken)
        return sendLogResult
    }
}

@MainActor
final class MockUserDirectoryService: UserDirectoryService {
    var fetchUsersHandler: ((String, Int, String?) async throws -> AppUserCollection)?
    var fetchUserResult = makeUser()
    var updatedUserAfterSave = makeUser(firstName: "Обновленный")
    var shouldThrowOnDelete = false

    private(set) var fetchUsersCalls: [UserFetchCall] = []
    private(set) var fetchUserCalls: [(userId: Int, accessToken: String)] = []
    private(set) var updateCurrentUserPayload: AppUserUpdatePayload?
    private(set) var updateUserCall: (userId: Int, payload: AppUserUpdatePayload, accessToken: String)?
    private(set) var deleteCurrentUserAccessToken: String?
    private(set) var deleteUserCall: (userId: Int, accessToken: String)?

    func fetchUsers(
        accessToken: String,
        page: Int,
        searchQuery: String?
    ) async throws -> AppUserCollection {
        fetchUsersCalls.append(
            UserFetchCall(
                accessToken: accessToken,
                page: page,
                searchQuery: searchQuery
            )
        )

        if let fetchUsersHandler {
            return try await fetchUsersHandler(accessToken, page, searchQuery)
        }

        return makeUserCollection()
    }

    func fetchUser(userId: Int, accessToken: String) async throws -> AppUser {
        fetchUserCalls.append((userId, accessToken))
        return fetchUserResult
    }

    func updateCurrentUser(payload: AppUserUpdatePayload, accessToken: String) async throws {
        updateCurrentUserPayload = payload
    }

    func updateUser(userId: Int, payload: AppUserUpdatePayload, accessToken: String) async throws {
        updateUserCall = (userId, payload, accessToken)
        fetchUserResult = updatedUserAfterSave
    }

    func deleteCurrentUser(accessToken: String) async throws {
        deleteCurrentUserAccessToken = accessToken
    }

    func deleteUser(userId: Int, accessToken: String) async throws {
        deleteUserCall = (userId, accessToken)

        if shouldThrowOnDelete {
            throw APIError.transportError("Delete failed")
        }
    }
}

@MainActor
final class MockDepartmentLookupService: DepartmentLookupService {
    var departments: [AppDepartment] = [makeDepartment()]
    var error: Error?
    private(set) var fetchDepartmentsCallCount = 0

    func fetchDepartments() async throws -> [AppDepartment] {
        fetchDepartmentsCallCount += 1

        if let error {
            throw error
        }

        return departments
    }
}

@MainActor
final class MockRoleLookupService: RoleLookupService {
    var roles: [AppRole] = [makeRole()]

    func fetchRoles(accessToken: String) async throws -> [AppRole] {
        roles
    }
}

func makeAuthResponse(
    message: String = "OK",
    tokenType: String? = "Bearer",
    accessToken: String? = "test-token",
    user: AppUser? = makeUser()
) -> AppAuthResponse {
    AppAuthResponse(
        message: message,
        tokenType: tokenType,
        accessToken: accessToken,
        user: user
    )
}

func makeDepartment(
    id: Int = AppTestingFixtures.defaultDepartment.id,
    name: String = AppTestingFixtures.defaultDepartment.name
) -> AppDepartment {
    AppDepartment(
        id: id,
        name: name
    )
}

func makeRole(
    id: Int = AppTestingFixtures.defaultRole.id,
    name: String = AppTestingFixtures.defaultRole.name
) -> AppRole {
    AppRole(
        id: id,
        name: name
    )
}

func makeTicket(
    id: Int = 1,
    description: String = "Тестовая заявка",
    contactPhone: String? = "+79990000000",
    senderId: Int = 10,
    employeeId: Int? = nil,
    typeId: Int = AppTestingFixtures.defaultTicketType.id,
    typeName: String = AppTestingFixtures.defaultTicketType.name,
    statusId: Int = AppTestingFixtures.defaultTicketStatus.id,
    statusName: String = AppTestingFixtures.defaultTicketStatus.name,
    createdAt: String = "2026-04-21T12:00:00.000000Z",
    senderName: String = "Пользователь Тест",
    employeeName: String? = nil
) -> AppTicket {
    AppTicket(
        id: id,
        description: description,
        contactPhone: contactPhone,
        senderId: senderId,
        employeeId: employeeId,
        typeId: typeId,
        typeName: typeName,
        statusId: statusId,
        statusName: statusName,
        createdAt: createdAt,
        senderName: senderName,
        employeeName: employeeName
    )
}

func makeTicketCollection(
    data: [AppTicket] = [makeTicket()],
    currentPage: Int = 1,
    lastPage: Int = 1,
    perPage: Int = 15,
    total: Int? = nil
) -> AppTicketCollection {
    AppTicketCollection(
        data: data,
        meta: AppTicketCollectionMeta(
            currentPage: currentPage,
            lastPage: lastPage,
            perPage: perPage,
            total: total ?? data.count
        )
    )
}

func makeStatus(
    id: Int = AppTestingFixtures.defaultTicketStatus.id,
    name: String = AppTestingFixtures.defaultTicketStatus.name
) -> AppTicketStatus {
    AppTicketStatus(
        id: id,
        name: name
    )
}

func makeTicketType(
    id: Int = AppTestingFixtures.defaultTicketType.id,
    name: String = AppTestingFixtures.defaultTicketType.name
) -> AppTicketType {
    AppTicketType(
        id: id,
        name: name
    )
}

func makeLog(
    id: Int = 1,
    message: String = "Тестовое сообщение",
    ticketId: Int = 1,
    senderId: Int? = 10,
    employeeId: Int? = nil,
    createdAt: String = "2026-04-21T12:00:00.000000Z",
    senderName: String? = "Пользователь Тест",
    employeeName: String? = nil,
    authorName: String = "Пользователь Тест",
    isEmployeeMessage: Bool = false
) -> AppTicketLog {
    AppTicketLog(
        id: id,
        message: message,
        ticketId: ticketId,
        senderId: senderId,
        employeeId: employeeId,
        createdAt: createdAt,
        senderName: senderName,
        employeeName: employeeName,
        authorName: authorName,
        isEmployeeMessage: isEmployeeMessage
    )
}

func makeUser(
    id: Int = 1,
    email: String = "user@example.com",
    firstName: String = "Иван",
    lastName: String = "Иванов",
    middleName: String = "Иванович",
    secondaryEmail: String? = "notify@example.com",
    roleId: Int? = 3,
    roleName: String? = nil,
    departmentId: Int? = 1,
    departmentName: String? = nil,
    requiresGoogleRegistrationCompletion: Bool = false
) -> AppUser {
    AppUser(
        id: id,
        email: email,
        firstName: firstName,
        lastName: lastName,
        middleName: middleName,
        fullName: "\(lastName) \(firstName) \(middleName)".trimmingCharacters(in: .whitespaces),
        secondaryEmail: secondaryEmail,
        roleId: roleId,
        roleName: roleName ?? AppTestingFixtures.roleName(for: roleId),
        departmentId: departmentId,
        departmentName: departmentName ?? AppTestingFixtures.departmentName(for: departmentId),
        requiresGoogleRegistrationCompletion: requiresGoogleRegistrationCompletion
    )
}

func makeUserCollection(
    data: [AppUser] = [makeUser()],
    currentPage: Int = 1,
    lastPage: Int = 1,
    perPage: Int = 15,
    total: Int? = nil
) -> AppUserCollection {
    AppUserCollection(
        data: data,
        meta: AppUserCollectionMeta(
            currentPage: currentPage,
            lastPage: lastPage,
            perPage: perPage,
            total: total ?? data.count
        )
    )
}
