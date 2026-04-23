import Foundation

protocol UserDirectoryService {
    func fetchUsers(
        accessToken: String,
        page: Int,
        searchQuery: String?
    ) async throws -> AppUserCollection

    func fetchUser(userId: Int, accessToken: String) async throws -> AppUser
    func updateCurrentUser(payload: AppUserUpdatePayload, accessToken: String) async throws
    func updateUser(userId: Int, payload: AppUserUpdatePayload, accessToken: String) async throws
    func deleteCurrentUser(accessToken: String) async throws
    func deleteUser(userId: Int, accessToken: String) async throws
}
