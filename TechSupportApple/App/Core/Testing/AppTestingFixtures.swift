import Foundation

enum AppTestingFixtures {
    static let departments: [AppDepartment] = [
        AppDepartment(id: 1, name: "ИТ отдел"),
        AppDepartment(id: 2, name: "Отдел кадров")
    ]

    static let roles: [AppRole] = [
        AppRole(id: 1, name: "Пользователь"),
        AppRole(id: 2, name: "Сотрудник"),
        AppRole(id: 3, name: "Администратор")
    ]

    static let ticketTypes: [AppTicketType] = [
        AppTicketType(id: 1, name: "Настройка программ"),
        AppTicketType(id: 2, name: "Установка программ"),
        AppTicketType(id: 3, name: "Техподдержка edu.amchs.ru"),
        AppTicketType(id: 4, name: "Техподдержка Среда")
    ]

    static let ticketStatuses: [AppTicketStatus] = [
        AppTicketStatus(id: 1, name: "Не рассмотрен"),
        AppTicketStatus(id: 2, name: "На рассмотрении"),
        AppTicketStatus(id: 3, name: "Выполнен")
    ]

    static let defaultDepartment: AppDepartment = departments[0]
    static let defaultRole: AppRole = roles[0]
    static let defaultTicketType: AppTicketType = ticketTypes[0]
    static let defaultTicketStatus: AppTicketStatus = ticketStatuses[0]

    static func departmentName(for departmentId: Int?) -> String? {
        guard let departmentId else {
            return nil
        }

        return departments.first(where: { $0.id == departmentId })?.name
    }

    static func roleName(for roleId: Int?) -> String? {
        guard let roleId else {
            return nil
        }

        return roles.first(where: { $0.id == roleId })?.name
    }

    static func makeTestingUser(
        id: Int = 100,
        email: String,
        firstName: String = "Тест",
        lastName: String = "Пользователь",
        middleName: String = "Системный",
        roleId: Int = 1,
        departmentId: Int = 1
    ) -> AppUser {
        let trimmedFirstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedLastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedMiddleName = middleName.trimmingCharacters(in: .whitespacesAndNewlines)

        let fullNameParts = [trimmedLastName, trimmedFirstName, trimmedMiddleName]
            .filter { !$0.isEmpty }

        return AppUser(
            id: id,
            email: email,
            firstName: trimmedFirstName,
            lastName: trimmedLastName,
            middleName: trimmedMiddleName,
            fullName: fullNameParts.joined(separator: " "),
            secondaryEmail: nil,
            roleId: roleId,
            roleName: roleName(for: roleId),
            departmentId: departmentId,
            departmentName: departmentName(for: departmentId),
            requiresGoogleRegistrationCompletion: false
        )
    }

    static func makeTestingTicket(
        id: Int = 900,
        description: String = "Тестовая заявка",
        contactPhone: String? = "+7 (999) 111-22-33",
        senderId: Int = 100,
        employeeId: Int? = nil,
        typeId: Int = 1,
        typeName: String = "Настройка программ",
        statusId: Int = 1,
        statusName: String = "Не рассмотрен",
        createdAt: String = "2026-04-22 10:00:00",
        senderName: String = "Пользователь Тест",
        employeeName: String? = nil
    ) -> AppTicket {
        AppTicket(
            id: id,
            description: description,
            contactPhone: contactPhone,
            senderId: senderId,
            employeeId: employeeId,
            typeId: typeId,
            typeName: typeName,
            statusId: statusId,
            statusName: statusName,
            createdAt: createdAt,
            senderName: senderName,
            employeeName: employeeName
        )
    }
}
