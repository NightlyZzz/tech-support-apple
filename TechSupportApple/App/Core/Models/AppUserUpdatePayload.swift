import Foundation

struct AppUserUpdatePayload: Encodable {
    let firstName: String?
    let lastName: String?
    let middleName: String?
    let email: String?
    let secondaryEmail: String?
    let departmentId: Int?
    let roleId: Int?
    let newPassword: String?

    enum CodingKeys: String, CodingKey {
        case firstName = "first_name"
        case lastName = "last_name"
        case middleName = "middle_name"
        case email
        case secondaryEmail = "secondary_email"
        case departmentId = "department_id"
        case roleId = "role_id"
        case newPassword = "new_password"
    }
}
