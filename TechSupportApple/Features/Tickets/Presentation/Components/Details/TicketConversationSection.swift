import SwiftUI

struct TicketConversationSection: View {
    let logs: [AppTicketLog]
    let isLoading: Bool
    @Binding var draftMessage: String
    let isSendingMessage: Bool
    let currentUserId: Int?
    let canWrite: Bool
    let currentStatusName: String
    let onSend: () async -> Void

    var body: some View {
        AppCard {
            headerSection
            conversationBody
            composerSection
        }
    }

    private var headerSection: some View {
        HStack(alignment: .top, spacing: AppSpacing.large) {
            HStack(alignment: .center, spacing: AppSpacing.medium) {
                AppSectionIcon(
                    systemImage: "message",
                    size: 48,
                    cornerRadius: AppCorners.field,
                    iconSize: 20
                )

                VStack(alignment: .leading, spacing: AppSpacing.extraSmall) {
                    Text("Переписка")
                        .font(AppFonts.sectionTitle)
                        .foregroundStyle(AppColors.primaryText)

                    Text("\(logs.count) сообщений")
                        .font(AppFonts.body)
                        .foregroundStyle(AppColors.secondaryText)
                }
            }

            Spacer()

            TicketStatusBadge(title: currentStatusName)
        }
    }

    @ViewBuilder
    private var conversationBody: some View {
        if isLoading && logs.isEmpty {
            AppLoadingView("Загрузка сообщений...")
                .frame(maxWidth: .infinity, minHeight: 260)
        } else if logs.isEmpty {
            emptyConversationView
        } else {
            messagesView
        }
    }

    private var emptyConversationView: some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            Text("В этой заявке пока нет сообщений.")
                .font(AppFonts.body)
                .foregroundStyle(AppColors.secondaryText)

            Text("Отправьте первое сообщение ниже, чтобы начать переписку.")
                .font(AppFonts.caption)
                .foregroundStyle(AppColors.tertiaryText)
        }
        .frame(maxWidth: .infinity, minHeight: 220, alignment: .topLeading)
        .padding(AppSpacing.medium)
        .background(AppColors.ticketInfoBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                .stroke(AppColors.ticketInfoBorder, lineWidth: 1)
        )
    }

    private var messagesView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: AppSpacing.messageStackGap) {
                    ForEach(logs) { log in
                        TicketMessageBubble(
                            log: log,
                            currentUserId: currentUserId
                        )
                        .id(log.id)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(AppSpacing.medium)
            }
            .frame(maxWidth: .infinity)
            .frame(height: conversationHeight)
            .background(AppColors.ticketInfoBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                    .stroke(AppColors.ticketInfoBorder, lineWidth: 1)
            )
            .onAppear {
                scrollToBottom(with: proxy, animated: false)
            }
            .onChange(of: logs.count) { _, _ in
                scrollToBottom(with: proxy, animated: true)
            }
        }
    }

    @ViewBuilder
    private var composerSection: some View {
        if canWrite {
            HStack(alignment: .bottom, spacing: AppSpacing.medium) {
                AppMessageComposerTextView(
                    text: $draftMessage,
                    isDisabled: isSendingMessage
                ) {
                    guard canSubmitMessage else {
                        return
                    }

                    Task {
                        await onSend()
                    }
                }
                .frame(
                    minHeight: AppSpacing.messageComposerMinHeight,
                    maxHeight: AppSpacing.messageComposerMaxHeight
                )
                .padding(.horizontal, AppSpacing.small)
                .padding(.vertical, AppSpacing.small)
                .background(AppColors.fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                        .stroke(AppColors.border, lineWidth: 1)
                )
                .frame(maxWidth: .infinity)

                AppPrimaryButton(
                    "Отправить",
                    isLoading: isSendingMessage,
                    isDisabled: !canSubmitMessage
                ) {
                    Task {
                        await onSend()
                    }
                }
                .frame(width: 170)
            }
        } else {
            Text("Переписка по этой заявке закрыта")
                .font(AppFonts.body)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, AppSpacing.medium)
                .padding(.vertical, AppSpacing.medium)
                .background(AppColors.fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                        .stroke(AppColors.border, style: StrokeStyle(lineWidth: 1, dash: [6]))
                )
        }
    }

    private var conversationHeight: CGFloat {
        #if os(macOS)
        return 430
        #else
        return 340
        #endif
    }

    private var canSubmitMessage: Bool {
        canWrite && !isSendingMessage && !draftMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func scrollToBottom(with proxy: ScrollViewProxy, animated: Bool) {
        guard let lastLog = logs.last else {
            return
        }

        if animated {
            withAnimation(.easeOut(duration: 0.2)) {
                proxy.scrollTo(lastLog.id, anchor: .bottom)
            }
        } else {
            proxy.scrollTo(lastLog.id, anchor: .bottom)
        }
    }
}
