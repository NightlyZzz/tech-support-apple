import SwiftUI

struct TicketListCardContent: View {
    let ticket: AppTicket

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.large) {
            headerSection
            metaSection
            descriptionSection
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var headerSection: some View {
        HStack(alignment: .top, spacing: AppSpacing.medium) {
            VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {
                Text(ticket.typeName)
                    .font(AppFonts.cardHeadline)
                    .foregroundStyle(AppColors.primaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text("Заявка #\(ticket.id)")
                    .font(AppFonts.body)
                    .foregroundStyle(AppColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer(minLength: AppSpacing.medium)

            TicketStatusBadge(title: ticket.statusName)
        }
    }

    private var metaSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            TicketInfoLine(
                systemImage: "person",
                value: ticket.senderName
            )

            TicketInfoLine(
                systemImage: "calendar",
                value: AppDateTimeFormatter.date(ticket.createdAt)
            )

            TicketInfoLine(
                systemImage: "clock",
                value: AppDateTimeFormatter.time(ticket.createdAt)
            )

            TicketInfoLine(
                systemImage: "person.badge.plus",
                value: ticket.employeeName ?? "Не назначен"
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            Label("Описание", systemImage: "doc.text")
                .font(AppFonts.captionSemibold)
                .foregroundStyle(AppColors.primaryText)

            Text(ticket.description)
                .font(AppFonts.body)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, minHeight: AppSpacing.ticketDescriptionMinHeight, alignment: .topLeading)
                .lineLimit(4)
                .multilineTextAlignment(.leading)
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
