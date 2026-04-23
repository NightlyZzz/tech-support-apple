import Foundation

protocol AccessTokenStore {
    func saveAccessToken(_ accessToken: String) throws
    func loadAccessToken() throws -> String?
    func clearAccessToken() throws
}
