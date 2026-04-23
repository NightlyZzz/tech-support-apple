import Foundation

struct AppAuthResponse: Decodable {
    let message: String
    let tokenType: String?
    let accessToken: String?
    let user: AppUser?
}
