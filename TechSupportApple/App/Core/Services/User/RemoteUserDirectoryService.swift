import Foundation

final class RemoteUserDirectoryService: UserDirectoryService {
    private let apiClient: APIClient
    private let appEnvironment: AppEnvironment

    init(
        apiClient: APIClient,
        appEnvironment: AppEnvironment
    ) {
        self.apiClient = apiClient
        self.appEnvironment = appEnvironment
    }

    func fetchUsers(
        accessToken: String,
        page: Int,
        searchQuery: String?
    ) async throws -> AppUserCollection {
        let url = try makeUsersURL(
            page: page,
            searchQuery: searchQuery
        )

        let response = try await apiClient.get(
            url: url,
            accessToken: accessToken,
            responseType: AppUserCollection.self
        )

        return response
    }

    func fetchUser(userId: Int, accessToken: String) async throws -> AppUser {
        let response = try await apiClient.get(
            url: appEnvironment.endpointURL("user/\(userId)"),
            accessToken: accessToken,
            responseType: AppUserEnvelope.self
        )

        return response.data
    }

    func updateCurrentUser(payload: AppUserUpdatePayload, accessToken: String) async throws {
        _ = try await apiClient.put(
            url: appEnvironment.endpointURL("user"),
            body: payload,
            accessToken: accessToken,
            responseType: AppOperationMessageResponse.self
        ) as AppOperationMessageResponse
    }

    func updateUser(userId: Int, payload: AppUserUpdatePayload, accessToken: String) async throws {
        _ = try await apiClient.put(
            url: appEnvironment.endpointURL("user/\(userId)"),
            body: payload,
            accessToken: accessToken,
            responseType: AppOperationMessageResponse.self
        ) as AppOperationMessageResponse
    }

    func deleteCurrentUser(accessToken: String) async throws {
        _ = try await apiClient.delete(
            url: appEnvironment.endpointURL("user"),
            accessToken: accessToken,
            responseType: AppOperationMessageResponse.self
        ) as AppOperationMessageResponse
    }

    func deleteUser(userId: Int, accessToken: String) async throws {
        _ = try await apiClient.delete(
            url: appEnvironment.endpointURL("user/\(userId)"),
            accessToken: accessToken,
            responseType: AppOperationMessageResponse.self
        ) as AppOperationMessageResponse
    }

    private func makeUsersURL(
        page: Int,
        searchQuery: String?
    ) throws -> URL {
        guard var components = URLComponents(
            url: appEnvironment.endpointURL("user/all"),
            resolvingAgainstBaseURL: true
        ) else {
            throw APIError.transportError("Некорректный адрес запроса списка пользователей")
        }

        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: String(max(page, 1)))
        ]

        let trimmedSearchQuery = searchQuery?
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if let trimmedSearchQuery, !trimmedSearchQuery.isEmpty {
            queryItems.append(
                URLQueryItem(name: "search", value: trimmedSearchQuery)
            )
        }

        components.queryItems = queryItems

        guard let url = components.url?.absoluteURL else {
            throw APIError.transportError("Некорректный адрес запроса списка пользователей")
        }

        return url
    }
}

private struct AppOperationMessageResponse: Decodable {
    let message: String?
}
