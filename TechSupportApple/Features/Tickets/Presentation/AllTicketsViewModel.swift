import Foundation
import Combine

@MainActor
final class AllTicketsViewModel: BaseTicketsListViewModel {
    @Published private(set) var tickets: [AppTicket] = []
    @Published private(set) var availableStatuses: [AppTicketStatus] = []
    @Published var selectedStatusId = 0

    private var hasLoadedStatuses = false
    private var assigningTicketIds: Set<Int> = []

    func loadTicketsIfNeeded(accessToken: String?) async {
        latestAccessToken = accessToken

        await connectRealtimeIfNeeded(
            accessToken: accessToken,
            channelName: "tickets.all"
        )

        if !hasLoadedStatuses {
            await loadStatuses(accessToken: accessToken)
        }

        if hasLoadedTickets {
            await refreshTickets(accessToken: accessToken)
            return
        }

        await reloadTickets(accessToken: accessToken)
    }

    func applyStatusFilter(
        _ statusId: Int,
        accessToken: String?
    ) async {
        selectedStatusId = statusId
        await loadFirstPage(accessToken: accessToken)
    }

    func assignTicketToCurrentEmployee(
        ticketId: Int,
        employeeId: Int?,
        accessToken: String?
    ) async {
        guard let employeeId else {
            errorMessage = "Отсутствует идентификатор сотрудника"
            return
        }

        guard let resolvedAccessToken = resolveRequiredAccessToken(accessToken) else {
            return
        }

        guard !assigningTicketIds.contains(ticketId) else {
            return
        }

        assigningTicketIds.insert(ticketId)
        errorMessage = nil

        defer {
            assigningTicketIds.remove(ticketId)
        }

        do {
            let updatedTicket = try await ticketService.assignTicketToEmployee(
                ticketId: ticketId,
                employeeId: employeeId,
                accessToken: resolvedAccessToken
            )

            applyTicketUpdate(updatedTicket)
            await loadFirstPage(accessToken: accessToken)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func isAssigning(ticketId: Int) -> Bool {
        assigningTicketIds.contains(ticketId)
    }

    override func reloadTickets(accessToken: String?) async {
        await performTicketsLoad(
            accessToken: accessToken,
            loadAction: { [ticketService, selectedStatusId] accessToken, page in
                try await ticketService.fetchAllTickets(
                    accessToken: accessToken,
                    page: page,
                    statusId: selectedStatusId == 0 ? nil : selectedStatusId
                )
            },
            applyTickets: { [weak self] loadedTickets in
                self?.tickets = loadedTickets
            }
        )
    }

    private func applyTicketUpdate(_ updatedTicket: AppTicket) {
        if let index = tickets.firstIndex(where: { $0.id == updatedTicket.id }) {
            tickets[index] = updatedTicket
            return
        }

        tickets.insert(updatedTicket, at: 0)
    }

    private func loadStatuses(accessToken: String?) async {
        guard let loadedStatuses = await loadTicketStatuses(accessToken: accessToken) else {
            availableStatuses = []
            return
        }

        availableStatuses = loadedStatuses
        hasLoadedStatuses = true
    }
}
