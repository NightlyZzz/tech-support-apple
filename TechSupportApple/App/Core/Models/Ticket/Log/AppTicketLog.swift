import Foundation

struct AppTicketLog: Codable, Equatable, Identifiable {
    let id: Int
    let message: String
    let ticketId: Int
    let senderId: Int?
    let employeeId: Int?
    let createdAt: String
    let senderName: String?
    let employeeName: String?
    let authorName: String
    let isEmployeeMessage: Bool
}
