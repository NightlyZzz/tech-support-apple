import Foundation

final class RemoteDepartmentLookupService: DepartmentLookupService {
    private let apiClient: APIClient
    private let appEnvironment: AppEnvironment

    init(
        apiClient: APIClient,
        appEnvironment: AppEnvironment
    ) {
        self.apiClient = apiClient
        self.appEnvironment = appEnvironment
    }

    func fetchDepartments() async throws -> [AppDepartment] {
        let response = try await apiClient.get(
            url: appEnvironment.publicEndpointURL("departments"),
            responseType: AppDepartmentCollection.self
        )

        return response.data
    }
}
