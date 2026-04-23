import SwiftUI

struct TicketContactsCard: View {
    let ticket: AppTicket
    let availableStatuses: [AppTicketStatus]
    @Binding var selectedStatusId: Int
    let canManageStatus: Bool
    let isUpdatingStatus: Bool
    let onStatusChange: () async -> Void

    var body: some View {
        AppCardSection(
            "Статус заявки",
            subtitle: "Текущий исполнитель и изменение статуса",
            systemImage: "person.badge.key"
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.medium) {
                TicketStatusBadge(title: currentStatusName)

                TicketDetailRow(
                    icon: "person.badge.key",
                    title: "Сотрудник",
                    value: ticket.employeeName ?? "Не назначен",
                    usesPanel: true
                )

                if canManageStatus {
                    AppMenuField(
                        "Изменить статус",
                        items: availableStatuses,
                        selectedId: editableStatusId
                    ) { status in
                        status.name
                    }
                    .disabled(isUpdatingStatus)
                    .onChange(of: selectedStatusId) { _, newValue in
                        guard newValue != ticket.statusId else {
                            return
                        }

                        Task {
                            await onStatusChange()
                        }
                    }
                }
            }
        }
    }

    private var editableStatusId: Binding<Int?> {
        Binding(
            get: { selectedStatusId },
            set: { newValue in
                selectedStatusId = newValue ?? ticket.statusId
            }
        )
    }

    private var currentStatusName: String {
        availableStatuses.first(where: { $0.id == selectedStatusId })?.name ?? ticket.statusName
    }
}
