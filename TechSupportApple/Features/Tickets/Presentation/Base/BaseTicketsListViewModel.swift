import Foundation
import Combine

@MainActor
class BaseTicketsListViewModel: ObservableObject {
    @Published private(set) var isLoading = false
    @Published var errorMessage: String?
    @Published private(set) var currentPage = 1
    @Published private(set) var lastPage = 1
    @Published private(set) var totalTickets = 0

    let ticketService: TicketService
    private let realtimeSubscriptionController: AppRealtimeSubscriptionController

    var hasLoadedTickets = false
    var latestAccessToken: String?

    init(
        ticketService: TicketService? = nil,
        realtimeService: AppRealtimeService? = nil
    ) {
        let serviceContainer = AppServiceContainer.shared
        let resolvedRealtimeService = realtimeService ?? serviceContainer.makeRealtimeService()

        self.ticketService = ticketService ?? serviceContainer.ticketService
        self.realtimeSubscriptionController = AppRealtimeSubscriptionController(
            realtimeService: resolvedRealtimeService
        )
    }

    var canGoToPreviousPage: Bool {
        currentPage > 1
    }

    var canGoToNextPage: Bool {
        currentPage < lastPage
    }

    func refreshTickets(accessToken: String?) async {
        latestAccessToken = accessToken
        await reloadTickets(accessToken: accessToken)
    }

    func loadFirstPage(accessToken: String?) async {
        currentPage = 1
        await refreshTickets(accessToken: accessToken)
    }

    func goToPreviousPage(accessToken: String?) async {
        guard canGoToPreviousPage else {
            return
        }

        currentPage -= 1
        await refreshTickets(accessToken: accessToken)
    }

    func goToNextPage(accessToken: String?) async {
        guard canGoToNextPage else {
            return
        }

        currentPage += 1
        await refreshTickets(accessToken: accessToken)
    }

    func disconnectRealtime() {
        realtimeSubscriptionController.disconnect()
    }

    func connectRealtimeIfNeeded(
        accessToken: String?,
        channelName: String
    ) async {
        do {
            try await realtimeSubscriptionController.connectIfNeeded(
                accessToken: accessToken,
                channelName: channelName
            ) { [weak self] eventName, _ in
                self?.handleRealtimeEvent(eventName: eventName)
            }
        } catch {
            if errorMessage == nil || errorMessage?.isEmpty == true {
                errorMessage = error.localizedDescription
            }
        }
    }

    func handleRealtimeEvent(eventName: String) {
        guard eventName == "ticket.created" || eventName == "ticket.updated" else {
            return
        }

        Task {
            await loadFirstPage(accessToken: latestAccessToken)
        }
    }

    func performTicketsLoad(
        accessToken: String?,
        loadAction: (String, Int) async throws -> AppTicketCollection,
        applyTickets: ([AppTicket]) -> Void
    ) async {
        guard let accessToken = resolveRequiredAccessToken(accessToken) else {
            applyTickets([])
            applyPaginationMeta(nil)
            return
        }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            let collection = try await loadAction(accessToken, currentPage)
            applyTickets(collection.data)
            applyPaginationMeta(collection.meta)
            hasLoadedTickets = true
        } catch {
            applyTickets([])
            applyPaginationMeta(nil)
            errorMessage = error.localizedDescription
        }
    }

    func loadTicketStatuses(accessToken: String?) async -> [AppTicketStatus]? {
        guard let resolvedAccessToken = resolveRequiredAccessToken(accessToken) else {
            return nil
        }

        do {
            return try await ticketService.fetchTicketStatuses(
                accessToken: resolvedAccessToken
            )
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
    }

    func reloadTickets(accessToken: String?) async {
        assertionFailure("Subclasses must override reloadTickets(accessToken:)")
    }

    func resolveRequiredAccessToken(_ accessToken: String?) -> String? {
        guard let accessToken, !accessToken.isEmpty else {
            errorMessage = "Отсутствует токен доступа"
            return nil
        }

        return accessToken
    }

    private func applyPaginationMeta(_ meta: AppTicketCollectionMeta?) {
        currentPage = meta?.currentPage ?? 1
        lastPage = max(meta?.lastPage ?? 1, 1)
        totalTickets = max(meta?.total ?? 0, 0)
    }
}
