import Foundation
import Combine

@MainActor
final class CreateTicketViewModel: ObservableObject {
    @Published private(set) var ticketTypes: [AppTicketType] = []
    @Published private(set) var isLoadingTypes = false
    @Published private(set) var isCreatingTicket = false
    @Published var selectedTicketTypeId: Int?
    @Published var draftContactPhone = ""
    @Published var draftDescription = ""
    @Published var errorMessage: String?

    private let ticketService: TicketService
    private var hasLoadedTicketTypes = false

    init(ticketService: TicketService? = nil) {
        let serviceContainer = AppServiceContainer.shared
        self.ticketService = ticketService ?? serviceContainer.ticketService
    }

    func loadTicketTypesIfNeeded(accessToken: String?) async {
        guard !hasLoadedTicketTypes else {
            return
        }

        guard let accessToken, !accessToken.isEmpty else {
            errorMessage = "Отсутствует токен доступа"
            return
        }

        isLoadingTypes = true
        errorMessage = nil

        defer {
            isLoadingTypes = false
        }

        do {
            let loadedTypes = try await ticketService.fetchTicketTypes(accessToken: accessToken)
            ticketTypes = loadedTypes

            if selectedTicketTypeId == nil {
                selectedTicketTypeId = loadedTypes.first?.id
            }

            hasLoadedTicketTypes = true
        } catch {
            ticketTypes = []
            errorMessage = error.localizedDescription
        }
    }

    func createTicket(accessToken: String?) async -> Bool {
        guard let accessToken, !accessToken.isEmpty else {
            errorMessage = "Отсутствует токен доступа"
            return false
        }

        guard let selectedTicketTypeId else {
            errorMessage = "Не выбран тип заявки"
            return false
        }

        let trimmedDescription = draftDescription.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedDescription.isEmpty else {
            errorMessage = "Описание не может быть пустым"
            return false
        }

        guard let normalizedPhone = PhoneNumberFormatter.apiFormatted(draftContactPhone) else {
            errorMessage = "Контактный телефон заполнен некорректно"
            return false
        }

        isCreatingTicket = true
        errorMessage = nil

        defer {
            isCreatingTicket = false
        }

        do {
            _ = try await ticketService.createTicket(
                description: trimmedDescription,
                contactPhone: normalizedPhone,
                ticketTypeId: selectedTicketTypeId,
                accessToken: accessToken
            )

            resetForm()

            AppToastCenter.shared.show(
                title: "Заявка создана",
                message: "Обращение успешно отправлено в систему.",
                style: .success
            )

            return true
        } catch {
            errorMessage = error.localizedDescription

            AppToastCenter.shared.show(
                title: "Не удалось создать заявку",
                message: error.localizedDescription,
                style: .error
            )

            return false
        }
    }

    private func resetForm() {
        draftDescription = ""
        draftContactPhone = ""
        selectedTicketTypeId = ticketTypes.first?.id
    }
}
