import Foundation
import Combine

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var authMode: AuthMode = .login
    @Published var email = ""
    @Published var password = ""
    @Published var firstName = ""
    @Published var lastName = ""
    @Published var middleName = ""
    @Published var departments: [AppDepartment] = []
    @Published var selectedDepartmentId: Int?
    @Published var isDepartmentsLoading = false
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let deviceName: String
    private let departmentLookupService: DepartmentLookupService
    private var hasLoadedDepartments = false

    init(
        departmentLookupService: DepartmentLookupService? = nil,
        deviceName: String? = nil
    ) {
        let serviceContainer = AppServiceContainer.shared

        self.deviceName = deviceName ?? serviceContainer.appEnvironment.defaultDeviceName
        self.departmentLookupService = departmentLookupService ?? serviceContainer.departmentLookupService
    }

    func handleModeChange() async {
        errorMessage = nil

        guard authMode == .register else {
            return
        }

        await loadDepartmentsIfNeeded()
    }

    func loadDepartmentsIfNeeded() async {
        guard authMode == .register else {
            return
        }

        guard !hasLoadedDepartments else {
            return
        }

        isDepartmentsLoading = true

        defer {
            isDepartmentsLoading = false
        }

        do {
            let fetchedDepartments = try await departmentLookupService.fetchDepartments()
            departments = fetchedDepartments
            selectedDepartmentId = fetchedDepartments.first?.id
            hasLoadedDepartments = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func submit(using appSessionStore: AppSessionStore) async {
        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            switch authMode {
            case .login:
                try await appSessionStore.login(
                    email: normalized(email),
                    password: password,
                    deviceName: deviceName
                )
            case .register:
                guard let departmentId = selectedDepartmentId else {
                    throw APIError.invalidDepartmentIdentifier
                }

                try await appSessionStore.register(
                    email: normalized(email),
                    password: password,
                    firstName: normalized(firstName),
                    lastName: normalized(lastName),
                    middleName: normalized(middleName),
                    departmentId: departmentId,
                    deviceName: deviceName
                )
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
