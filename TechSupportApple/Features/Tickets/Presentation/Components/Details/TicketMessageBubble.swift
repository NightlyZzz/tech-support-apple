import SwiftUI

struct TicketMessageBubble: View {
    let log: AppTicketLog
    let currentUserId: Int?

    var body: some View {
        HStack(alignment: .bottom) {
            if isOwnMessage {
                Spacer(minLength: AppSpacing.extraLarge)
            }

            VStack(alignment: isOwnMessage ? .trailing : .leading, spacing: AppSpacing.extraSmall) {
                Text(displayAuthorName)
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.tertiaryText)
                    .frame(maxWidth: messageMaxWidth, alignment: isOwnMessage ? .trailing : .leading)

                Text(log.message)
                    .font(AppFonts.bodySemibold)
                    .foregroundStyle(isOwnMessage ? AppColors.buttonPrimaryText : AppColors.primaryText)
                    .multilineTextAlignment(isOwnMessage ? .trailing : .leading)
                    .padding(.horizontal, AppSpacing.medium)
                    .padding(.vertical, 12)
                    .background(isOwnMessage ? AppColors.accent : AppColors.ticketMetaBackground)
                    .clipShape(bubbleShape)
                    .overlay(
                        bubbleShape
                            .stroke(isOwnMessage ? AppColors.accent.opacity(0.18) : AppColors.border, lineWidth: 1)
                    )
                    .frame(maxWidth: messageMaxWidth, alignment: isOwnMessage ? .trailing : .leading)

                Text(AppDateTimeFormatter.format(log.createdAt))
                    .font(AppFonts.caption)
                    .foregroundStyle(AppColors.tertiaryText)
                    .frame(maxWidth: messageMaxWidth, alignment: isOwnMessage ? .trailing : .leading)
            }

            if !isOwnMessage {
                Spacer(minLength: AppSpacing.extraLarge)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var isOwnMessage: Bool {
        guard let currentUserId else {
            return false
        }

        return log.senderId == currentUserId || log.employeeId == currentUserId
    }

    private var displayAuthorName: String {
        if isOwnMessage {
            return "Вы"
        }

        if let senderId = log.senderId {
            let senderName = (log.senderName ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            return senderName.isEmpty ? "Пользователь #\(senderId)" : senderName
        }

        if let employeeId = log.employeeId {
            return "Сотрудник #\(employeeId)"
        }

        return "Удаленный пользователь"
    }

    private var messageMaxWidth: CGFloat {
        #if os(macOS)
        return 360
        #else
        return 300
        #endif
    }

    private var bubbleShape: UnevenRoundedRectangle {
        if isOwnMessage {
            return UnevenRoundedRectangle(
                cornerRadii: .init(
                    topLeading: 18,
                    bottomLeading: 18,
                    bottomTrailing: 8,
                    topTrailing: 18
                ),
                style: .continuous
            )
        }

        return UnevenRoundedRectangle(
            cornerRadii: .init(
                topLeading: 8,
                bottomLeading: 18,
                bottomTrailing: 18,
                topTrailing: 18
            ),
            style: .continuous
        )
    }
}
