import Foundation

protocol RoleLookupService {
    func fetchRoles(accessToken: String) async throws -> [AppRole]
}
