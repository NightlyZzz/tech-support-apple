import SwiftUI

struct TicketSummaryCard: View {
    let ticket: AppTicket

    var body: some View {
        AppCardSection(
            "Заявка #\(ticket.id)",
            subtitle: "Основная информация по обращению",
            systemImage: "ticket"
        ) {
            VStack(spacing: AppSpacing.medium) {
                TicketDetailRow(
                    icon: "ticket",
                    title: "Тип",
                    value: ticket.typeName,
                    usesPanel: true
                )

                TicketDetailRow(
                    icon: "person",
                    title: "Пользователь",
                    value: ticket.senderName,
                    usesPanel: true
                )

                TicketDetailRow(
                    icon: "phone",
                    title: "Телефон",
                    value: PhoneNumberFormatter.format(ticket.contactPhone),
                    usesPanel: true
                )

                TicketDetailRow(
                    icon: "calendar",
                    title: "Создана",
                    value: AppDateTimeFormatter.format(ticket.createdAt),
                    usesPanel: true
                )

                descriptionPanel
            }
        }
    }

    private var descriptionPanel: some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            Label("Описание", systemImage: "doc.text")
                .font(AppFonts.captionSemibold)
                .foregroundStyle(AppColors.primaryText)

            Text(ticket.description)
                .font(AppFonts.body)
                .foregroundStyle(AppColors.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppSpacing.medium)
        .background(AppColors.ticketInfoBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                .stroke(AppColors.ticketInfoBorder, lineWidth: 1)
        )
    }
}
