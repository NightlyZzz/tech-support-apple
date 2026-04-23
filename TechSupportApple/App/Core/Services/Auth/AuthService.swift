import Foundation

protocol AuthService {
    func login(
        email: String,
        password: String,
        deviceName: String
    ) async throws -> AppAuthResponse

    func register(
        email: String,
        password: String,
        firstName: String,
        lastName: String,
        middleName: String,
        departmentId: Int,
        deviceName: String
    ) async throws -> AppAuthResponse

    func fetchCurrentUser(accessToken: String) async throws -> AppUser

    func logout(accessToken: String) async throws
}
