import XCTest
@testable import TechSupportApple

@MainActor
final class CreateTicketViewModelTests: XCTestCase {
    func test_load_ticket_types_selects_first_type() async {
        let ticketService = MockTicketService()
        ticketService.fetchTicketTypesResult = [
            makeTicketType(id: 4, name: "Техподдержка"),
            makeTicketType(id: 5, name: "Среда")
        ]

        let viewModel = CreateTicketViewModel(ticketService: ticketService)

        await viewModel.loadTicketTypesIfNeeded(accessToken: "token")

        XCTAssertEqual(viewModel.ticketTypes.count, 2)
        XCTAssertEqual(viewModel.selectedTicketTypeId, 4)
    }

    func test_create_ticket_sends_normalized_phone_and_resets_form() async {
        let ticketService = MockTicketService()
        ticketService.fetchTicketTypesResult = [
            makeTicketType(id: 2, name: "Установка программ")
        ]

        let viewModel = CreateTicketViewModel(ticketService: ticketService)

        await viewModel.loadTicketTypesIfNeeded(accessToken: "token")
        viewModel.selectedTicketTypeId = 2
        viewModel.draftDescription = "Нужно установить программу"
        viewModel.draftContactPhone = "8 (999) 123-45-67"

        let isCreated = await viewModel.createTicket(accessToken: "token")

        XCTAssertTrue(isCreated)
        XCTAssertEqual(ticketService.createTicketCall?.description, "Нужно установить программу")
        XCTAssertEqual(ticketService.createTicketCall?.contactPhone, "+79991234567")
        XCTAssertEqual(ticketService.createTicketCall?.ticketTypeId, 2)
        XCTAssertEqual(viewModel.draftDescription, "")
        XCTAssertEqual(viewModel.draftContactPhone, "")
        XCTAssertEqual(viewModel.selectedTicketTypeId, 2)
    }

    func test_create_ticket_fails_for_invalid_phone() async {
        let ticketService = MockTicketService()
        let viewModel = CreateTicketViewModel(ticketService: ticketService)

        viewModel.selectedTicketTypeId = 1
        viewModel.draftDescription = "Описание"
        viewModel.draftContactPhone = "123"

        let isCreated = await viewModel.createTicket(accessToken: "token")

        XCTAssertFalse(isCreated)
        XCTAssertEqual(viewModel.errorMessage, "Контактный телефон заполнен некорректно")
        XCTAssertNil(ticketService.createTicketCall)
    }
}
