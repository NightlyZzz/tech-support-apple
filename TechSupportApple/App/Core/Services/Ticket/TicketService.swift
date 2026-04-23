import Foundation

protocol TicketService {
    func fetchMyTickets(
        accessToken: String,
        page: Int,
        statusId: Int?
    ) async throws -> AppTicketCollection

    func fetchAllTickets(
        accessToken: String,
        page: Int,
        statusId: Int?
    ) async throws -> AppTicketCollection

    func fetchTicketTypes(accessToken: String) async throws -> [AppTicketType]
    func fetchTicketStatuses(accessToken: String) async throws -> [AppTicketStatus]

    func createTicket(
        description: String,
        contactPhone: String,
        ticketTypeId: Int,
        accessToken: String
    ) async throws -> AppTicket

    func assignTicketToEmployee(
        ticketId: Int,
        employeeId: Int,
        accessToken: String
    ) async throws -> AppTicket

    func updateTicketStatus(
        ticketId: Int,
        statusId: Int,
        accessToken: String
    ) async throws -> AppTicket

    func fetchLogs(ticketId: Int, accessToken: String) async throws -> [AppTicketLog]
    func sendLog(ticketId: Int, message: String, accessToken: String) async throws -> AppTicketLog
}
