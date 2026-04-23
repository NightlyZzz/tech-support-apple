import Foundation
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var middleName = ""
    @Published var email = ""
    @Published var secondaryEmail = ""
    @Published var newPassword = ""
    @Published var selectedDepartmentId: Int?
    @Published private(set) var departments: [AppDepartment] = []
    @Published private(set) var isLoadingDepartments = false
    @Published private(set) var isSaving = false
    @Published private(set) var isDeleting = false
    @Published var errorMessage: String?

    private let userDirectoryService: UserDirectoryService
    private let departmentLookupService: DepartmentLookupService

    private var hasLoadedDepartments = false
    private var originalSnapshot = ProfileSnapshot.empty

    init(
        userDirectoryService: UserDirectoryService? = nil,
        departmentLookupService: DepartmentLookupService? = nil
    ) {
        let serviceContainer = AppServiceContainer.shared

        self.userDirectoryService = userDirectoryService ?? serviceContainer.userDirectoryService
        self.departmentLookupService = departmentLookupService ?? serviceContainer.departmentLookupService
    }

    var hasChanges: Bool {
        currentSnapshot != originalSnapshot
    }

    func sync(with user: AppUser?) {
        guard let user else {
            return
        }

        firstName = user.firstName
        lastName = user.lastName
        middleName = user.middleName
        email = user.email
        secondaryEmail = user.secondaryEmail ?? ""
        newPassword = ""
        selectedDepartmentId = user.departmentId
        errorMessage = nil
        originalSnapshot = currentSnapshot
    }

    func loadDepartmentsIfNeeded() async {
        guard !hasLoadedDepartments else {
            return
        }

        isLoadingDepartments = true
        errorMessage = nil

        defer {
            isLoadingDepartments = false
        }

        do {
            departments = try await departmentLookupService.fetchDepartments()
            hasLoadedDepartments = true
        } catch {
            departments = []
            handleError(
                error,
                title: "Не удалось загрузить отделы"
            )
        }
    }

    func saveProfile(
        accessToken: String?,
        refreshCurrentUser: () async throws -> Void
    ) async {
        guard hasChanges else {
            return
        }

        guard let accessToken = validatedAccessToken(
            accessToken,
            title: "Не удалось сохранить профиль"
        ) else {
            return
        }

        isSaving = true
        errorMessage = nil

        defer {
            isSaving = false
        }

        do {
            try await userDirectoryService.updateCurrentUser(
                payload: makeProfilePayload(),
                accessToken: accessToken
            )

            try await refreshCurrentUser()
            newPassword = ""
            originalSnapshot = currentSnapshot

            AppToastCenter.shared.show(
                title: "Профиль сохранен",
                message: "Изменения успешно применены.",
                style: .success
            )
        } catch {
            handleError(
                error,
                title: "Не удалось сохранить профиль"
            )
        }
    }

    func deleteProfile(
        accessToken: String?,
        onDeleted: () async -> Void
    ) async {
        guard let accessToken = validatedAccessToken(
            accessToken,
            title: "Не удалось удалить профиль"
        ) else {
            return
        }

        isDeleting = true
        errorMessage = nil

        defer {
            isDeleting = false
        }

        do {
            try await userDirectoryService.deleteCurrentUser(accessToken: accessToken)

            AppToastCenter.shared.show(
                title: "Профиль удален",
                message: "Ваша учетная запись успешно удалена.",
                style: .success
            )

            await onDeleted()
        } catch {
            handleError(
                error,
                title: "Не удалось удалить профиль"
            )
        }
    }

    private func validatedAccessToken(
        _ accessToken: String?,
        title: String
    ) -> String? {
        guard let accessToken, !accessToken.isEmpty else {
            let message = "Отсутствует токен доступа"
            errorMessage = message

            AppToastCenter.shared.show(
                title: title,
                message: "\(message).",
                style: .error
            )

            return nil
        }

        return accessToken
    }

    private func handleError(
        _ error: Error,
        title: String
    ) {
        errorMessage = error.localizedDescription

        AppToastCenter.shared.show(
            title: title,
            message: error.localizedDescription,
            style: .error
        )
    }

    private var currentSnapshot: ProfileSnapshot {
        ProfileSnapshot(
            firstName: normalized(firstName),
            lastName: normalized(lastName),
            middleName: normalized(middleName),
            email: normalized(email),
            secondaryEmail: normalizedOptional(secondaryEmail),
            departmentId: selectedDepartmentId,
            newPassword: normalizedOptional(newPassword)
        )
    }

    private func makeProfilePayload() -> AppUserUpdatePayload {
        AppUserUpdatePayload(
            firstName: normalized(firstName),
            lastName: normalized(lastName),
            middleName: normalized(middleName),
            email: normalized(email),
            secondaryEmail: normalizedOptional(secondaryEmail),
            departmentId: selectedDepartmentId,
            roleId: nil,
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

private struct ProfileSnapshot: Equatable {
    let firstName: String
    let lastName: String
    let middleName: String
    let email: String
    let secondaryEmail: String?
    let departmentId: Int?
    let newPassword: String?

    static let empty = ProfileSnapshot(
        firstName: "",
        lastName: "",
        middleName: "",
        email: "",
        secondaryEmail: nil,
        departmentId: nil,
        newPassword: nil
    )
}
