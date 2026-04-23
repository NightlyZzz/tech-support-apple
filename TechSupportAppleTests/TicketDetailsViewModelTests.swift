import XCTest
@testable import TechSupportApple

@MainActor
final class TicketDetailsViewModelTests: XCTestCase {
    func test_load_content_loads_logs_and_statuses() async {
        let ticketService = MockTicketService()
        let realtimeService = MockRealtimeService()

        ticketService.fetchLogsResult = [
            makeLog(id: 2, message: "Второе сообщение"),
            makeLog(id: 1, message: "Первое сообщение")
        ]
        ticketService.fetchTicketStatusesResult = [
            makeStatus(id: 1, name: "Не рассмотрен"),
            makeStatus(id: 2, name: "На рассмотрении")
        ]

        let viewModel = TicketDetailsViewModel(
            ticket: makeTicket(id: 25, statusId: 1),
            ticketService: ticketService,
            realtimeService: realtimeService
        )

        await viewModel.loadContentIfNeeded(
            accessToken: "token",
            canManageStatus: true
        )

        XCTAssertEqual(viewModel.logs.map(\.id), [1, 2])
        XCTAssertEqual(viewModel.availableStatuses.map(\.id), [1, 2])
        XCTAssertEqual(realtimeService.subscribedChannels, ["ticket.25"])
    }

    func test_send_message_appends_log_and_clears_draft() async {
        let ticketService = MockTicketService()
        ticketService.sendLogResult = makeLog(
            id: 10,
            message: "Новое сообщение",
            ticketId: 5
        )

        let viewModel = TicketDetailsViewModel(
            ticket: makeTicket(id: 5),
            ticketService: ticketService,
            realtimeService: MockRealtimeService()
        )

        viewModel.draftMessage = "  Новое сообщение  "

        await viewModel.sendMessage(accessToken: "token")

        XCTAssertEqual(ticketService.sendLogCall?.ticketId, 5)
        XCTAssertEqual(ticketService.sendLogCall?.message, "Новое сообщение")
        XCTAssertEqual(viewModel.logs.map(\.id), [10])
        XCTAssertEqual(viewModel.draftMessage, "")
    }

    func test_update_status_updates_ticket_and_selected_status() async {
        let ticketService = MockTicketService()
        ticketService.updateTicketStatusResult = makeTicket(
            id: 7,
            statusId: 3,
            statusName: "Решен"
        )

        let viewModel = TicketDetailsViewModel(
            ticket: makeTicket(id: 7, statusId: 2, statusName: "На рассмотрении"),
            ticketService: ticketService,
            realtimeService: MockRealtimeService()
        )

        viewModel.selectedStatusId = 3

        await viewModel.updateStatus(accessToken: "token")

        XCTAssertEqual(ticketService.updateStatusCall?.ticketId, 7)
        XCTAssertEqual(ticketService.updateStatusCall?.statusId, 3)
        XCTAssertEqual(viewModel.ticket.statusId, 3)
        XCTAssertEqual(viewModel.selectedStatusId, 3)
    }
}
