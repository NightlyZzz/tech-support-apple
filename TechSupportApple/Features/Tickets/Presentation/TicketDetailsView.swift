import SwiftUI

struct TicketDetailsView: View {
    @EnvironmentObject private var appSessionStore: AppSessionStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var viewModel: TicketDetailsViewModel

    init(ticket: AppTicket) {
        _viewModel = StateObject(
            wrappedValue: TicketDetailsViewModel(ticket: ticket)
        )
    }

    var body: some View {
        AppScreenContainer(
            screenTitle,
            maxContentWidth: AppSpacing.detailScreenMaxContentWidth
        ) {
            headerSection
        } content: {
            if let errorMessage = viewModel.errorMessage, !errorMessage.isEmpty {
                AppErrorCard(errorMessage)
            }

            if canOpenTicket {
                contentSection
            } else {
                restrictedSection
            }
        }
        .overlay(alignment: .topLeading) {
            testingAccessMarkers
        }
        .task {
            guard canOpenTicket else {
                return
            }

            await viewModel.loadContentIfNeeded(
                accessToken: appSessionStore.accessToken,
                canManageStatus: canManageStatus
            )
        }
        .onDisappear {
            viewModel.disconnectRealtime()
        }
    }

    private var screenTitle: String {
        canOpenTicket ? "Заявка" : "Заявка недоступна"
    }

    @ViewBuilder
    private var headerSection: some View {
        if canOpenTicket {
            accessibleHeaderSection
        } else {
            restrictedHeaderSection
        }
    }

    @ViewBuilder
    private var contentSection: some View {
        if AppLayout.isCompact(horizontalSizeClass) {
            VStack(alignment: .leading, spacing: AppLayout.sectionGap(horizontalSizeClass)) {
                leftColumn
                rightColumn
            }
        } else {
            HStack(alignment: .top, spacing: AppLayout.detailColumnsGap(horizontalSizeClass)) {
                leftColumn
                    .frame(width: AppSpacing.detailSidebarWidth)

                rightColumn
                    .frame(maxWidth: .infinity, alignment: .topLeading)
            }
        }
    }

    private var leftColumn: some View {
        VStack(alignment: .leading, spacing: AppLayout.sectionGap(horizontalSizeClass)) {
            TicketSummaryCard(ticket: viewModel.ticket)

            TicketContactsCard(
                ticket: viewModel.ticket,
                availableStatuses: viewModel.availableStatuses,
                selectedStatusId: Binding(
                    get: { viewModel.selectedStatusId ?? viewModel.ticket.statusId },
                    set: { viewModel.selectedStatusId = $0 }
                ),
                canManageStatus: canManageStatus,
                isUpdatingStatus: viewModel.isUpdatingStatus
            ) {
                await viewModel.updateStatus(accessToken: appSessionStore.accessToken)
            }
        }
    }

    private var rightColumn: some View {
        TicketConversationSection(
            logs: viewModel.logs,
            isLoading: viewModel.isLoading,
            draftMessage: $viewModel.draftMessage,
            isSendingMessage: viewModel.isSendingMessage,
            currentUserId: currentUser?.id,
            canWrite: canWriteToConversation,
            currentStatusName: viewModel.ticket.statusName
        ) {
            await viewModel.sendMessage(accessToken: appSessionStore.accessToken)
        }
    }

    private var currentUser: AppUser? {
        appSessionStore.currentUser
    }

    private var canOpenTicket: Bool {
        guard let currentUser else {
            return false
        }

        return currentUser.canOpen(ticket: viewModel.ticket)
    }

    private var canManageStatus: Bool {
        guard let currentUser else {
            return false
        }

        return currentUser.canManageStatus(for: viewModel.ticket)
    }

    private var canWriteToConversation: Bool {
        guard let currentUser else {
            return false
        }

        return currentUser.canWriteInConversation(for: viewModel.ticket)
    }

    private var testingAccessMarkers: some View {
        VStack(alignment: .leading, spacing: 6) {
            if canOpenTicket {
                Text("ticketDetails.accessible.header")
                    .font(.system(size: 12))
                    .foregroundStyle(.clear)
                    .frame(width: 24, height: 24)
                    .background(Color.white.opacity(0.001))
                    .accessibilityIdentifier("ticketDetails.accessible.header")
                    .accessibilityLabel("ticketDetails.accessible.header")
            } else {
                Text("ticketDetails.restricted.header")
                    .font(.system(size: 12))
                    .foregroundStyle(.clear)
                    .frame(width: 24, height: 24)
                    .background(Color.white.opacity(0.001))
                    .accessibilityIdentifier("ticketDetails.restricted.header")
                    .accessibilityLabel("ticketDetails.restricted.header")

                Text("ticketDetails.restricted.message")
                    .font(.system(size: 12))
                    .foregroundStyle(.clear)
                    .frame(width: 24, height: 24)
                    .background(Color.white.opacity(0.001))
                    .accessibilityIdentifier("ticketDetails.restricted.message")
                    .accessibilityLabel("ticketDetails.restricted.message")
            }
        }
        .padding(.leading, 8)
        .padding(.top, 8)
        .allowsHitTesting(false)
        .accessibilityElement(children: .contain)
    }

    private var accessibleHeaderSection: some View {
        AppScreenHeaderCard(
            title: "Заявка #\(viewModel.ticket.id)",
            subtitle: "Просмотр информации по обращению и переписки по заявке",
            systemImage: "ticket"
        ) {
            ViewThatFits {
                HStack(spacing: AppSpacing.small) {
                    TicketStatusBadge(title: viewModel.ticket.statusName)
                    AppBadge(viewModel.ticket.senderName)
                    AppBadge("\(viewModel.logs.count) сообщений")
                }

                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    TicketStatusBadge(title: viewModel.ticket.statusName)
                    AppBadge(viewModel.ticket.senderName)
                    AppBadge("\(viewModel.logs.count) сообщений")
                }
            }
        }
    }

    private var restrictedHeaderSection: some View {
        AppScreenHeaderCard(
            title: "Заявка недоступна",
            subtitle: "Эта заявка недоступна для вашей учетной записи.",
            systemImage: "lock.slash"
        ) {
            EmptyView()
        }
    }

    private var restrictedSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.medium) {
            Text("Доступ запрещен")
                .font(AppFonts.sectionTitle)
                .accessibilityIdentifier("ticketDetails.restricted.title")

            Text("Эта заявка недоступна для вашей учетной записи")
                .font(AppFonts.bodySemibold)
                .foregroundStyle(AppColors.secondaryText)

            Text("У вас нет прав для открытия этой заявки.")
                .font(AppFonts.body)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AppSpacing.large)
        .background(AppColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppCorners.card, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppCorners.card, style: .continuous)
                .stroke(AppColors.border, lineWidth: 1)
        )
        .accessibilityIdentifier("ticketDetails.restricted.section")
    }
}
