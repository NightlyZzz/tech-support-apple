import Foundation
import Combine

@MainActor
final class TicketDetailsViewModel: ObservableObject {
    @Published private(set) var ticket: AppTicket
    @Published private(set) var logs: [AppTicketLog] = []
    @Published private(set) var availableStatuses: [AppTicketStatus] = []
    @Published private(set) var isLoading = false
    @Published private(set) var isSendingMessage = false
    @Published private(set) var isUpdatingStatus = false
    @Published var selectedStatusId: Int?
    @Published var draftMessage = ""
    @Published var errorMessage: String?

    private let ticketService: TicketService
    private let realtimeSubscriptionController: AppRealtimeSubscriptionController
    private let payloadDecoder = TicketDetailsRealtimePayloadDecoder()
    private let ticketId: Int

    private var hasLoadedLogs = false
    private var hasLoadedStatuses = false

    init(
        ticket: AppTicket,
        ticketService: TicketService? = nil,
        realtimeService: AppRealtimeService? = nil
    ) {
        let serviceContainer = AppServiceContainer.shared
        let resolvedRealtimeService = realtimeService ?? serviceContainer.makeRealtimeService()

        self.ticket = ticket
        self.ticketId = ticket.id
        self.selectedStatusId = ticket.statusId
        self.ticketService = ticketService ?? serviceContainer.ticketService
        self.realtimeSubscriptionController = AppRealtimeSubscriptionController(
            realtimeService: resolvedRealtimeService
        )
    }

    func loadContentIfNeeded(
        accessToken: String?,
        canManageStatus: Bool
    ) async {
        guard let resolvedAccessToken = resolveAccessToken(accessToken) else {
            return
        }

        if !hasLoadedLogs {
            await loadLogs(accessToken: resolvedAccessToken)
        }

        if canManageStatus && !hasLoadedStatuses {
            await loadStatuses(accessToken: resolvedAccessToken)
        }

        await connectRealtimeIfNeeded(accessToken: resolvedAccessToken)
    }

    func refreshContent(
        accessToken: String?,
        canManageStatus: Bool
    ) async {
        guard let resolvedAccessToken = resolveAccessToken(accessToken) else {
            return
        }

        await loadLogs(accessToken: resolvedAccessToken)

        if canManageStatus {
            await loadStatuses(accessToken: resolvedAccessToken)
        }

        await connectRealtimeIfNeeded(accessToken: resolvedAccessToken)
    }

    func sendMessage(accessToken: String?) async {
        let trimmedMessage = draftMessage.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedMessage.isEmpty else {
            errorMessage = "Сообщение не может быть пустым"
            return
        }

        guard let resolvedAccessToken = resolveAccessToken(accessToken) else {
            return
        }

        isSendingMessage = true
        errorMessage = nil

        defer {
            isSendingMessage = false
        }

        do {
            let newLog = try await ticketService.sendLog(
                ticketId: ticketId,
                message: trimmedMessage,
                accessToken: resolvedAccessToken
            )

            appendLogIfNeeded(newLog)
            draftMessage = ""
            hasLoadedLogs = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateStatus(accessToken: String?) async {
        guard let selectedStatusId else {
            errorMessage = "Статус не выбран"
            return
        }

        guard selectedStatusId != ticket.statusId else {
            return
        }

        guard let resolvedAccessToken = resolveAccessToken(accessToken) else {
            return
        }

        guard !isUpdatingStatus else {
            return
        }

        isUpdatingStatus = true
        errorMessage = nil

        defer {
            isUpdatingStatus = false
        }

        do {
            let updatedTicket = try await ticketService.updateTicketStatus(
                ticketId: ticketId,
                statusId: selectedStatusId,
                accessToken: resolvedAccessToken
            )

            applyTicketUpdate(updatedTicket)
        } catch {
            errorMessage = error.localizedDescription
            self.selectedStatusId = ticket.statusId
        }
    }

    func setStatusAndUpdate(
        _ statusId: Int,
        accessToken: String?
    ) async {
        guard statusId != ticket.statusId else {
            selectedStatusId = statusId
            return
        }

        selectedStatusId = statusId
        await updateStatus(accessToken: accessToken)
    }

    func disconnectRealtime() {
        realtimeSubscriptionController.disconnect()
    }

    private func resolveAccessToken(_ accessToken: String?) -> String? {
        guard let accessToken, !accessToken.isEmpty else {
            errorMessage = "Отсутствует токен доступа"
            return nil
        }

        return accessToken
    }

    private func connectRealtimeIfNeeded(accessToken: String) async {
        do {
            try await realtimeSubscriptionController.connectIfNeeded(
                accessToken: accessToken,
                channelName: "ticket.\(ticketId)"
            ) { [weak self] eventName, payload in
                self?.handleRealtimeEvent(eventName: eventName, payload: payload)
            }
        } catch {
            if errorMessage == nil || errorMessage?.isEmpty == true {
                errorMessage = error.localizedDescription
            }
        }
    }

    private func handleRealtimeEvent(eventName: String, payload: String) {
        switch eventName {
        case "ticket.log.created":
            guard let log = payloadDecoder.decodeLog(from: payload) else {
                return
            }

            appendLogIfNeeded(log)
        case "ticket.updated":
            guard let updatedTicket = payloadDecoder.decodeTicket(from: payload) else {
                return
            }

            applyTicketUpdate(updatedTicket)
        default:
            break
        }
    }

    private func applyTicketUpdate(_ updatedTicket: AppTicket) {
        ticket = updatedTicket
        selectedStatusId = updatedTicket.statusId
    }

    private func appendLogIfNeeded(_ log: AppTicketLog) {
        guard !logs.contains(where: { $0.id == log.id }) else {
            return
        }

        logs.append(log)
        logs.sort { firstLog, secondLog in
            firstLog.id < secondLog.id
        }
    }

    private func loadLogs(accessToken: String) async {
        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        do {
            let loadedLogs = try await ticketService.fetchLogs(
                ticketId: ticketId,
                accessToken: accessToken
            )

            logs = loadedLogs.sorted { firstLog, secondLog in
                firstLog.id < secondLog.id
            }
            hasLoadedLogs = true
        } catch {
            logs = []
            errorMessage = error.localizedDescription
        }
    }

    private func loadStatuses(accessToken: String) async {
        do {
            let loadedStatuses = try await ticketService.fetchTicketStatuses(accessToken: accessToken)
            availableStatuses = loadedStatuses
            selectedStatusId = ticket.statusId
            hasLoadedStatuses = true
        } catch {
            availableStatuses = []
            errorMessage = error.localizedDescription
        }
    }
}
