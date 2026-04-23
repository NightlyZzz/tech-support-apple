import XCTest
@testable import TechSupportApple

@MainActor
final class TicketsPaginationAndFilterTests: XCTestCase {
    func test_my_tickets_filter_resets_page_and_requests_first_page_with_status() async {
        let ticketService = MockTicketService()
        let realtimeService = MockRealtimeService()

        ticketService.fetchTicketStatusesResult = [
            makeStatus(id: 1, name: "Не рассмотрен"),
            makeStatus(id: 2, name: "На рассмотрении")
        ]

        ticketService.fetchMyTicketsHandler = { _, page, statusId in
            makeTicketCollection(
                data: [makeTicket(id: page)],
                currentPage: page,
                lastPage: 3,
                total: 31
            )
        }

        let viewModel = TicketsViewModel(
            ticketService: ticketService,
            realtimeService: realtimeService
        )

        await viewModel.loadTicketsIfNeeded(
            accessToken: "token",
            currentUserId: 12
        )
        await viewModel.goToNextPage(accessToken: "token")
        await viewModel.applyStatusFilter(2, accessToken: "token")

        XCTAssertEqual(viewModel.currentPage, 1)
        XCTAssertEqual(viewModel.lastPage, 3)
        XCTAssertEqual(viewModel.totalTickets, 31)
        XCTAssertEqual(ticketService.fetchMyTicketsCalls.last?.page, 1)
        XCTAssertEqual(ticketService.fetchMyTicketsCalls.last?.statusId, 2)
        XCTAssertEqual(realtimeService.subscribedChannels, ["App.Models.User.12"])
    }

    func test_all_tickets_next_page_keeps_active_status_filter() async {
        let ticketService = MockTicketService()
        let realtimeService = MockRealtimeService()

        ticketService.fetchTicketStatusesResult = [
            makeStatus(id: 1, name: "Не рассмотрен"),
            makeStatus(id: 3, name: "Решен")
        ]

        ticketService.fetchAllTicketsHandler = { _, page, statusId in
            makeTicketCollection(
                data: [makeTicket(id: page, statusId: statusId ?? 1)],
                currentPage: page,
                lastPage: 4,
                total: 40
            )
        }

        let viewModel = AllTicketsViewModel(
            ticketService: ticketService,
            realtimeService: realtimeService
        )

        await viewModel.loadTicketsIfNeeded(accessToken: "token")
        await viewModel.applyStatusFilter(3, accessToken: "token")
        await viewModel.goToNextPage(accessToken: "token")

        XCTAssertEqual(viewModel.currentPage, 2)
        XCTAssertEqual(ticketService.fetchAllTicketsCalls.last?.page, 2)
        XCTAssertEqual(ticketService.fetchAllTicketsCalls.last?.statusId, 3)
        XCTAssertEqual(realtimeService.subscribedChannels, ["tickets.all"])
    }
}
