import Foundation

struct AppUser: Codable, Equatable, Identifiable {
    let id: Int
    let email: String
    let firstName: String
    let lastName: String
    let middleName: String
    let fullName: String
    let secondaryEmail: String?
    let roleId: Int?
    let roleName: String?
    let departmentId: Int?
    let departmentName: String?
    let requiresGoogleRegistrationCompletion: Bool

    var isDefaultUser: Bool {
        roleId == 1
    }

    var isSupportEmployee: Bool {
        roleId == 2
    }

    var isAdministrator: Bool {
        roleId == 3
    }

    var canCreateTickets: Bool {
        isDefaultUser
    }

    var canViewAllTickets: Bool {
        isSupportEmployee || isAdministrator
    }

    var canManageUsers: Bool {
        isAdministrator
    }

    var initials: String {
        let source = fullName.trimmingCharacters(in: .whitespacesAndNewlines)

        if !source.isEmpty {
            let parts = source.split(separator: " ")
            let letters = parts.prefix(2).compactMap { $0.first }
            let value = String(letters)

            if !value.isEmpty {
                return value.uppercased()
            }
        }

        if let firstLetter = email.first {
            return String(firstLetter).uppercased()
        }

        return "U"
    }

    func canOpen(ticket: AppTicket) -> Bool {
        if isAdministrator {
            return true
        }

        if isDefaultUser {
            return ticket.senderId == id
        }

        if isSupportEmployee {
            return ticket.employeeId == id
        }

        return false
    }

    func canOpenFromAllTicketsList(ticket: AppTicket) -> Bool {
        if isAdministrator {
            return true
        }

        if isSupportEmployee {
            return ticket.employeeId == id
        }

        return false
    }

    func canWriteInConversation(for ticket: AppTicket) -> Bool {
        guard canOpen(ticket: ticket) else {
            return false
        }

        if isAdministrator {
            return ticket.isInReview
        }

        if isSupportEmployee {
            return ticket.isInReview
        }

        if isDefaultUser {
            return ticket.isPending || ticket.isInReview
        }

        return false
    }

    func canManageStatus(for ticket: AppTicket) -> Bool {
        if isAdministrator {
            return true
        }

        if isSupportEmployee {
            return ticket.employeeId == id
        }

        return false
    }

    func canTakeInProgress(ticket: AppTicket) -> Bool {
        guard isSupportEmployee || isAdministrator else {
            return false
        }

        return ticket.isPending && ticket.isUnassigned
    }
}
