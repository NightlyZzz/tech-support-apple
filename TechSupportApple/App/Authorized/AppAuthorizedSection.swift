import SwiftUI

enum AppAuthorizedSection: String, CaseIterable, Identifiable {
    case myTickets
    case createTicket
    case allTickets
    case users
    case settings
    case profile

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .myTickets:
            return "Мои заявки"
        case .createTicket:
            return "Создать заявку"
        case .allTickets:
            return "Все заявки"
        case .users:
            return "Пользователи"
        case .settings:
            return "Настройки"
        case .profile:
            return "Профиль"
        }
    }

    var systemImage: String {
        switch self {
        case .myTickets:
            return "list.bullet.rectangle"
        case .createTicket:
            return "square.and.pencil"
        case .allTickets:
            return "rectangle.stack"
        case .users:
            return "person.2"
        case .settings:
            return "gearshape"
        case .profile:
            return "person.crop.circle"
        }
    }

    var accessibilityIdentifier: String {
        "authorized.section.\(rawValue)"
    }

    static func availableSections(for user: AppUser?) -> [AppAuthorizedSection] {
        guard let user else {
            return [.myTickets, .settings, .profile]
        }

        var sections: [AppAuthorizedSection] = [.myTickets]

        if user.canCreateTickets {
            sections.append(.createTicket)
        }

        if user.canViewAllTickets {
            sections.append(.allTickets)
        }

        if user.canManageUsers {
            sections.append(.users)
        }

        sections.append(.settings)
        sections.append(.profile)

        return sections
    }
}
