import SwiftUI

struct TicketStatusManagementCard: View {
    let availableStatuses: [AppTicketStatus]
    let currentStatusId: Int
    @Binding var selectedStatusId: Int
    let isUpdatingStatus: Bool
    let onUpdate: () async -> Void

    var body: some View {
        AppCard {
            AppSectionHeader(
                "Изменить статус",
                subtitle: nil
            )

            VStack(alignment: .leading, spacing: AppSpacing.medium) {
                TicketStatusBadge(title: currentStatusName)

                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    Text("Изменить статус")
                        .font(AppFonts.fieldLabel)
                        .foregroundStyle(AppColors.secondaryText)

                    Picker(
                        "Изменить статус",
                        selection: $selectedStatusId
                    ) {
                        ForEach(availableStatuses) { status in
                            Text(status.name).tag(status.id)
                        }
                    }
                    .pickerStyle(.menu)
                    .font(AppFonts.body)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, AppSpacing.medium)
                    .frame(height: AppSpacing.fieldHeight)
                    .background(AppColors.fieldBackground)
                    .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                            .stroke(AppColors.border, lineWidth: 1)
                    )
                    .disabled(isUpdatingStatus)
                    .onChange(of: selectedStatusId) { _, newValue in
                        guard newValue != currentStatusId else {
                            return
                        }

                        Task {
                            await onUpdate()
                        }
                    }
                }
            }
        }
    }

    private var currentStatusName: String {
        availableStatuses.first(where: { $0.id == selectedStatusId })?.name
        ?? availableStatuses.first(where: { $0.id == currentStatusId })?.name
        ?? "Не выбран"
    }
}
