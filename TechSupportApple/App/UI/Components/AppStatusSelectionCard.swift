import SwiftUI

struct AppStatusSelectionCard<ExtraContent: View>: View {
    private let title: String
    private let systemImage: String
    private let currentStatusTitle: String
    private let fieldTitle: String
    private let availableStatuses: [AppTicketStatus]
    @Binding private var selectedStatusId: Int
    private let currentStatusId: Int
    private let isDisabled: Bool
    private let extraContent: ExtraContent
    private let onStatusChange: () async -> Void

    init(
        title: String,
        systemImage: String,
        currentStatusTitle: String,
        fieldTitle: String = "Изменить статус",
        availableStatuses: [AppTicketStatus],
        selectedStatusId: Binding<Int>,
        currentStatusId: Int,
        isDisabled: Bool,
        @ViewBuilder extraContent: () -> ExtraContent,
        onStatusChange: @escaping () async -> Void
    ) {
        self.title = title
        self.systemImage = systemImage
        self.currentStatusTitle = currentStatusTitle
        self.fieldTitle = fieldTitle
        self.availableStatuses = availableStatuses
        self._selectedStatusId = selectedStatusId
        self.currentStatusId = currentStatusId
        self.isDisabled = isDisabled
        self.extraContent = extraContent()
        self.onStatusChange = onStatusChange
    }

    var body: some View {
        AppCardSection(
            title,
            systemImage: systemImage
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.medium) {
                TicketStatusBadge(title: currentStatusTitle)
                extraContent

                AppMenuField(
                    fieldTitle,
                    items: availableStatuses,
                    selectedId: menuSelection
                ) { status in
                    status.name
                }
                .disabled(isDisabled)
                .onChange(of: selectedStatusId) { _, newValue in
                    guard newValue != currentStatusId else {
                        return
                    }

                    Task {
                        await onStatusChange()
                    }
                }
            }
        }
    }

    private var menuSelection: Binding<Int?> {
        Binding(
            get: { selectedStatusId },
            set: { newValue in
                if let newValue {
                    selectedStatusId = newValue
                }
            }
        )
    }
}
