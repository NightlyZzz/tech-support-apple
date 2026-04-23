import Foundation

final class RemoteRoleLookupService: RoleLookupService {
    private let apiClient: APIClient
    private let appEnvironment: AppEnvironment

    init(
        apiClient: APIClient,
        appEnvironment: AppEnvironment
    ) {
        self.apiClient = apiClient
        self.appEnvironment = appEnvironment
    }

    func fetchRoles(accessToken: String) async throws -> [AppRole] {
        let response = try await apiClient.get(
            url: appEnvironment.endpointURL("role/all"),
            accessToken: accessToken,
            responseType: AppRoleCollection.self
        )

        return response.data
    }
}
