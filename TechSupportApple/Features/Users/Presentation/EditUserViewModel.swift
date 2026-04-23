import Foundation
import Combine

@MainActor
final class EditUserViewModel: ObservableObject {
    @Published private(set) var user: AppUser?
    @Published private(set) var departments: [AppDepartment] = []
    @Published private(set) var roles: [AppRole] = []
    @Published private(set) var isLoading = false
    @Published private(set) var isSaving = false
    @Published private(set) var isDeleting = false
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var middleName = ""
    @Published var email = ""
    @Published var secondaryEmail = ""
    @Published var newPassword = ""
    @Published var selectedDepartmentId: Int?
    @Published var selectedRoleId: Int?
    @Published var errorMessage: String?
    @Published private(set) var shouldDismiss = false

    private let userId: Int
    private let userDirectoryService: UserDirectoryService
    private let departmentLookupService: DepartmentLookupService
    private let roleLookupService: RoleLookupService
    private let realtimeSubscriptionController: AppRealtimeSubscriptionController

    private var hasLoadedScreen = false
    private var latestAccessToken: String?
    private var originalSnapshot = EditUserSnapshot.empty

    init(
        userId: Int,
        userDirectoryService: UserDirectoryService? = nil,
        departmentLookupService: DepartmentLookupService? = nil,
        roleLookupService: RoleLookupService? = nil,
        realtimeService: AppRealtimeService? = nil
    ) {
        let serviceContainer = AppServiceContainer.shared
        let resolvedRealtimeService = realtimeService ?? serviceContainer.makeRealtimeService()

        self.userId = userId
        self.userDirectoryService = userDirectoryService ?? serviceContainer.userDirectoryService
        self.departmentLookupService = departmentLookupService ?? serviceContainer.departmentLookupService
        self.roleLookupService = roleLookupService ?? serviceContainer.roleLookupService
        self.realtimeSubscriptionController = AppRealtimeSubscriptionController(
            realtimeService: resolvedRealtimeService
        )
    }

    var screenTitle: String {
        user?.fullName.isEmpty == false ? user?.fullName ?? "Редактирование пользователя" : "Редактирование пользователя"
    }

    var hasChanges: Bool {
        currentSnapshot != originalSnapshot
    }

    func loadIfNeeded(accessToken: String?) async {
        latestAccessToken = accessToken

        if hasLoadedScreen {
            await refresh(accessToken: accessToken)
            return
        }

        await loadScreen(accessToken: accessToken)
        await connectRealtimeIfNeeded(accessToken: accessToken)
    }

    func refresh(accessToken: String?) async {
        latestAccessToken = accessToken
        await loadScreen(accessToken: accessToken)
        await connectRealtimeIfNeeded(accessToken: accessToken)
    }

    func saveChanges(accessToken: String?) async {
        guard hasChanges else {
            return
        }

        guard let accessToken = validatedAccessToken(
            accessToken,
            title: "Не удалось сохранить пользователя"
        ) else {
            return
        }

        isSaving = true
        errorMessage = nil

        defer {
            isSaving = false
        }

        do {
            try await userDirectoryService.updateUser(
                userId: userId,
                payload: makeUpdatePayload(),
                accessToken: accessToken
            )

            let updatedUser = try await userDirectoryService.fetchUser(
                userId: userId,
                accessToken: accessToken
            )

            applyUser(updatedUser, resetSnapshot: true)

            AppToastCenter.shared.show(
                title: "Пользователь сохранен",
                message: "Изменения пользователя успешно применены.",
                style: .success
            )
        } catch {
            handleError(
                error,
                title: "Не удалось сохранить пользователя"
            )
        }
    }

    func deleteUser(accessToken: String?) async -> Bool {
        guard let accessToken = validatedAccessToken(
            accessToken,
            title: "Не удалось удалить пользователя"
        ) else {
            return false
        }

        isDeleting = true
        errorMessage = nil

        defer {
            isDeleting = false
        }

        do {
            try await userDirectoryService.deleteUser(
                userId: userId,
                accessToken: accessToken
            )

            AppToastCenter.shared.show(
                title: "Пользователь удален",
                message: "Пользователь был успешно удален.",
                style: .success
            )

            return true
        } catch {
            handleError(
                error,
                title: "Не удалось удалить пользователя"
            )

            return false
        }
    }

    func disconnectRealtime() {
        realtimeSubscriptionController.disconnect()
    }

    private func loadScreen(accessToken: String?) async {
        guard let accessToken = validatedAccessToken(
            accessToken,
            title: "Не удалось загрузить пользователя",
            showsToast: false
        ) else {
            return
        }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            async let loadedUser = userDirectoryService.fetchUser(
                userId: userId,
                accessToken: accessToken
            )
            async let loadedDepartments = departmentLookupService.fetchDepartments()
            async let loadedRoles = roleLookupService.fetchRoles(accessToken: accessToken)

            let resolvedUser = try await loadedUser
            let resolvedDepartments = try await loadedDepartments
            let resolvedRoles = try await loadedRoles

            departments = resolvedDepartments
            roles = resolvedRoles
            applyUser(resolvedUser, resetSnapshot: true)
            hasLoadedScreen = true
        } catch {
            handleError(
                error,
                title: "Не удалось загрузить пользователя",
                showsToast: false
            )
        }
    }

    private func connectRealtimeIfNeeded(accessToken: String?) async {
        do {
            try await realtimeSubscriptionController.connectIfNeeded(
                accessToken: accessToken,
                channelName: "App.Models.User.\(userId)"
            ) { [weak self] eventName, _ in
                self?.handleRealtimeEvent(eventName: eventName)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func handleRealtimeEvent(eventName: String) {
        switch eventName {
        case "user.updated":
            Task { [weak self] in
                await self?.reloadUserFromRealtime()
            }
        case "user.deleted":
            AppToastCenter.shared.show(
                title: "Пользователь удален",
                message: "Этот пользователь был удален в другой сессии.",
                style: .info
            )
            shouldDismiss = true
        default:
            break
        }
    }

    private func reloadUserFromRealtime() async {
        guard let accessToken = latestAccessToken, !accessToken.isEmpty else {
            return
        }

        do {
            let updatedUser = try await userDirectoryService.fetchUser(
                userId: userId,
                accessToken: accessToken
            )

            if hasChanges && !isSaving && !isDeleting {
                user = updatedUser
                return
            }

            applyUser(updatedUser, resetSnapshot: true)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func validatedAccessToken(
        _ accessToken: String?,
        title: String,
        showsToast: Bool = true
    ) -> String? {
        guard let accessToken, !accessToken.isEmpty else {
            let message = "Отсутствует токен доступа"
            errorMessage = message

            if showsToast {
                AppToastCenter.shared.show(
                    title: title,
                    message: "\(message).",
                    style: .error
                )
            }

            return nil
        }

        return accessToken
    }

    private func handleError(
        _ error: Error,
        title: String,
        showsToast: Bool = true
    ) {
        errorMessage = error.localizedDescription

        if showsToast {
            AppToastCenter.shared.show(
                title: title,
                message: error.localizedDescription,
                style: .error
            )
        }
    }

    private func applyUser(_ user: AppUser, resetSnapshot: Bool) {
        self.user = user
        firstName = user.firstName
        lastName = user.lastName
        middleName = user.middleName
        email = user.email
        secondaryEmail = user.secondaryEmail ?? ""
        newPassword = ""
        selectedDepartmentId = user.departmentId
        selectedRoleId = user.roleId

        if resetSnapshot {
            originalSnapshot = currentSnapshot
        }
    }

    private var currentSnapshot: EditUserSnapshot {
        EditUserSnapshot(
            firstName: normalized(firstName),
            lastName: normalized(lastName),
            middleName: normalized(middleName),
            email: normalized(email),
            secondaryEmail: normalizedOptional(secondaryEmail),
            departmentId: selectedDepartmentId,
            roleId: selectedRoleId,
            newPassword: normalizedOptional(newPassword)
        )
    }

    private func makeUpdatePayload() -> AppUserUpdatePayload {
        AppUserUpdatePayload(
            firstName: normalized(firstName),
            lastName: normalized(lastName),
            middleName: normalized(middleName),
            email: normalized(email),
            secondaryEmail: normalizedOptional(secondaryEmail),
            departmentId: selectedDepartmentId,
            roleId: selectedRoleId,
            newPassword: normalizedOptional(newPassword)
        )
    }

    private func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func normalizedOptional(_ value: String) -> String? {
        let trimmedValue = normalized(value)
        return trimmedValue.isEmpty ? nil : trimmedValue
    }
}

private struct EditUserSnapshot: Equatable {
    let firstName: String
    let lastName: String
    let middleName: String
    let email: String
    let secondaryEmail: String?
    let departmentId: Int?
    let roleId: Int?
    let newPassword: String?

    static let empty = EditUserSnapshot(
        firstName: "",
        lastName: "",
        middleName: "",
        email: "",
        secondaryEmail: nil,
        departmentId: nil,
        roleId: nil,
        newPassword: nil
    )
}
