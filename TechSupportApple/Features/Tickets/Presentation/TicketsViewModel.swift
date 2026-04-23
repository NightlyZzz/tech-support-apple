import Foundation
import Combine

@MainActor
final class TicketsViewModel: BaseTicketsListViewModel {
    @Published private(set) var tickets: [AppTicket] = []
    @Published private(set) var availableStatuses: [AppTicketStatus] = []
    @Published var selectedStatusId = 0

    private var hasLoadedStatuses = false

    func loadTicketsIfNeeded(accessToken: String?, currentUserId: Int?) async {
        latestAccessToken = accessToken

        if let currentUserId {
            await connectRealtimeIfNeeded(
                accessToken: accessToken,
                channelName: "App.Models.User.\(currentUserId)"
            )
        }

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

    override func reloadTickets(accessToken: String?) async {
        await performTicketsLoad(
            accessToken: accessToken,
            loadAction: { [ticketService, selectedStatusId] accessToken, page in
                try await ticketService.fetchMyTickets(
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

    private func loadStatuses(accessToken: String?) async {
        guard let loadedStatuses = await loadTicketStatuses(accessToken: accessToken) else {
            availableStatuses = []
            return
        }

        availableStatuses = loadedStatuses
        hasLoadedStatuses = true
    }
}
