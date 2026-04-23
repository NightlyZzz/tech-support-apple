import Foundation

struct AppTicket: Codable, Equatable, Identifiable {
    let id: Int
    let description: String
    let contactPhone: String?
    let senderId: Int
    let employeeId: Int?
    let typeId: Int
    let typeName: String
    let statusId: Int
    let statusName: String
    let createdAt: String
    let senderName: String
    let employeeName: String?

    var isPending: Bool {
        statusId == 1
    }

    var isInReview: Bool {
        statusId == 2
    }

    var isResolved: Bool {
        statusId == 3
    }

    var isUnassigned: Bool {
        employeeId == nil
    }
}
