import Foundation

final class RemoteTicketService: TicketService {
    private let apiClient: APIClient
    private let appEnvironment: AppEnvironment

    init(
        apiClient: APIClient,
        appEnvironment: AppEnvironment
    ) {
        self.apiClient = apiClient
        self.appEnvironment = appEnvironment
    }

    func fetchMyTickets(
        accessToken: String,
        page: Int,
        statusId: Int?
    ) async throws -> AppTicketCollection {
        let response = try await apiClient.get(
            url: pagedTicketURL(
                path: "ticket/my",
                page: page,
                statusId: statusId
            ),
            accessToken: accessToken,
            responseType: AppTicketCollection.self
        )

        return response
    }

    func fetchAllTickets(
        accessToken: String,
        page: Int,
        statusId: Int?
    ) async throws -> AppTicketCollection {
        let response = try await apiClient.get(
            url: pagedTicketURL(
                path: "ticket/all",
                page: page,
                statusId: statusId
            ),
            accessToken: accessToken,
            responseType: AppTicketCollection.self
        )

        return response
    }

    func fetchTicketTypes(accessToken: String) async throws -> [AppTicketType] {
        let response = try await apiClient.get(
            url: appEnvironment.endpointURL("ticket/type/all"),
            accessToken: accessToken,
            responseType: AppTicketTypeCollection.self
        )

        return response.data
    }

    func fetchTicketStatuses(accessToken: String) async throws -> [AppTicketStatus] {
        let response = try await apiClient.get(
            url: appEnvironment.endpointURL("ticket/status/all"),
            accessToken: accessToken,
            responseType: AppTicketStatusCollection.self
        )

        return response.data
    }

    func createTicket(
        description: String,
        contactPhone: String,
        ticketTypeId: Int,
        accessToken: String
    ) async throws -> AppTicket {
        let response = try await apiClient.post(
            url: appEnvironment.endpointURL("ticket"),
            body: AppCreateTicketRequestBody(
                description: description,
                contactPhone: contactPhone,
                ticketTypeId: ticketTypeId
            ),
            accessToken: accessToken,
            responseType: AppTicketEnvelope.self
        )

        return response.data
    }

    func assignTicketToEmployee(
        ticketId: Int,
        employeeId: Int,
        accessToken: String
    ) async throws -> AppTicket {
        let response = try await apiClient.put(
            url: appEnvironment.endpointURL("ticket/\(ticketId)"),
            body: AppAssignTicketRequestBody(employeeId: employeeId),
            accessToken: accessToken,
            responseType: AppTicketEnvelope.self
        )

        return response.data
    }

    func updateTicketStatus(
        ticketId: Int,
        statusId: Int,
        accessToken: String
    ) async throws -> AppTicket {
        let response = try await apiClient.put(
            url: appEnvironment.endpointURL("ticket/\(ticketId)"),
            body: AppUpdateTicketStatusRequestBody(ticketStatusId: statusId),
            accessToken: accessToken,
            responseType: AppTicketEnvelope.self
        )

        return response.data
    }

    func fetchLogs(ticketId: Int, accessToken: String) async throws -> [AppTicketLog] {
        let response = try await apiClient.get(
            url: appEnvironment.endpointURL("ticket/log/\(ticketId)"),
            accessToken: accessToken,
            responseType: AppTicketLogCollection.self
        )

        return response.data
    }

    func sendLog(ticketId: Int, message: String, accessToken: String) async throws -> AppTicketLog {
        let response = try await apiClient.post(
            url: appEnvironment.endpointURL("ticket/log/\(ticketId)"),
            body: AppAttachTicketLogRequestBody(message: message),
            accessToken: accessToken,
            responseType: AppTicketLogEnvelope.self
        )

        return response.data
    }

    private func pagedTicketURL(
        path: String,
        page: Int,
        statusId: Int?
    ) throws -> URL {
        guard var components = URLComponents(
            url: appEnvironment.endpointURL(path),
            resolvingAgainstBaseURL: false
        ) else {
            throw APIError.transportError("Некорректный URL списка заявок")
        }

        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: String(max(page, 1)))
        ]

        if let statusId, statusId > 0 {
            queryItems.append(
                URLQueryItem(name: "status", value: String(statusId))
            )
        }

        components.queryItems = queryItems

        guard let url = components.url else {
            throw APIError.transportError("Некорректный URL списка заявок")
        }

        return url
    }
}

private struct AppCreateTicketRequestBody: Encodable {
    let description: String
    let contactPhone: String
    let ticketTypeId: Int
}

private struct AppAssignTicketRequestBody: Encodable {
    let employeeId: Int
}

private struct AppUpdateTicketStatusRequestBody: Encodable {
    let ticketStatusId: Int
}

private struct AppAttachTicketLogRequestBody: Encodable {
    let message: String
}
