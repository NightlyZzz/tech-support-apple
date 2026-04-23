import Foundation

final class RemoteAuthService: AuthService {
    private let apiClient: APIClient
    private let appEnvironment: AppEnvironment

    init(
        apiClient: APIClient,
        appEnvironment: AppEnvironment
    ) {
        self.apiClient = apiClient
        self.appEnvironment = appEnvironment
    }

    func login(
        email: String,
        password: String,
        deviceName: String
    ) async throws -> AppAuthResponse {
        let requestBody = AppLoginRequestBody(
            email: email,
            password: password,
            deviceName: deviceName
        )

        return try await apiClient.post(
            url: appEnvironment.endpointURL("auth/login"),
            body: requestBody,
            responseType: AppAuthResponse.self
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
        let requestBody = AppRegisterRequestBody(
            email: email,
            password: password,
            firstName: firstName,
            lastName: lastName,
            middleName: middleName,
            departmentId: departmentId,
            deviceName: deviceName
        )

        return try await apiClient.post(
            url: appEnvironment.endpointURL("auth/register"),
            body: requestBody,
            responseType: AppAuthResponse.self
        )
    }

    func fetchCurrentUser(accessToken: String) async throws -> AppUser {
        let response = try await apiClient.get(
            url: appEnvironment.endpointURL("user"),
            accessToken: accessToken,
            responseType: AppUserEnvelope.self
        )

        return response.data
    }

    func logout(accessToken: String) async throws {
        let requestBody = EmptyRequestBody()

        _ = try await apiClient.post(
            url: appEnvironment.endpointURL("auth/logout"),
            body: requestBody,
            accessToken: accessToken,
            responseType: EmptyResponse.self
        ) as EmptyResponse
    }
}

private struct AppLoginRequestBody: Encodable {
    let email: String
    let password: String
    let deviceName: String
}

private struct AppRegisterRequestBody: Encodable {
    let email: String
    let password: String
    let firstName: String
    let lastName: String
    let middleName: String
    let departmentId: Int
    let deviceName: String
}

private struct EmptyRequestBody: Encodable {
}

private struct EmptyResponse: Decodable {
    let message: String?
}
