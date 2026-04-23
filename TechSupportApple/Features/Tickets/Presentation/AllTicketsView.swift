import SwiftUI

struct AllTicketsView: View {
    @EnvironmentObject private var appSessionStore: AppSessionStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var viewModel = AllTicketsViewModel()

    private var gridColumns: [GridItem] {
        AppLayout.adaptiveColumns(horizontalSizeClass)
    }

    var body: some View {
        AppScreenContainer("Все заявки", maxContentWidth: AppSpacing.detailScreenMaxContentWidth) {
            headerSection
        } content: {
            if canViewAllTickets {
                if let errorMessage = viewModel.errorMessage, !errorMessage.isEmpty {
                    AppErrorCard(errorMessage)
                }

                summarySection
                filterSection

                TicketsListScreen(
                    isLoading: viewModel.isLoading,
                    isEmpty: viewModel.tickets.isEmpty,
                    errorMessage: viewModel.errorMessage,
                    loadingTitle: "Загрузка заявок...",
                    listTitle: "Очередь заявок",
                    listSubtitle: "Общая очередь поддержки"
                ) {
                    VStack(alignment: .leading, spacing: AppSpacing.large) {
                        LazyVGrid(columns: gridColumns, spacing: AppSpacing.large) {
                            ForEach(viewModel.tickets) { ticket in
                                ticketCard(ticket)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                            }
                        }

                        AppPaginationControl(
                            currentPage: viewModel.currentPage,
                            totalPages: viewModel.lastPage,
                            onPrevious: {
                                Task {
                                    await viewModel.goToPreviousPage(accessToken: appSessionStore.accessToken)
                                }
                            },
                            onNext: {
                                Task {
                                    await viewModel.goToNextPage(accessToken: appSessionStore.accessToken)
                                }
                            }
                        )
                    }
                } emptyContent: {
                    TicketEmptyStateCard(
                        title: "Очередь пуста",
                        subtitle: "Сейчас доступных заявок нет",
                        message: "По текущему фильтру заявки не найдены."
                    )
                }
            } else {
                restrictedSection
            }
        }
        .task(id: appSessionStore.ticketsRefreshToken) {
            guard canViewAllTickets else {
                return
            }

            await viewModel.loadTicketsIfNeeded(accessToken: appSessionStore.accessToken)
        }
        .onDisappear {
            viewModel.disconnectRealtime()
        }
    }

    private var currentUser: AppUser? {
        appSessionStore.currentUser
    }

    private var canViewAllTickets: Bool {
        currentUser?.canViewAllTickets ?? false
    }

    private var headerSection: some View {
        AppScreenHeaderCard(
            title: "Все заявки",
            subtitle: "Общая очередь обращений для сотрудников и администраторов.",
            systemImage: "rectangle.stack.badge.person.crop"
        ) {
            ViewThatFits {
                HStack(spacing: AppSpacing.small) {
                    AppBadge("\(viewModel.totalTickets) шт.")
                    AppBadge("Очередь поддержки")
                }

                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    AppBadge("\(viewModel.totalTickets) шт.")
                    AppBadge("Очередь поддержки")
                }
            }
        }
    }

    private var summarySection: some View {
        AppCardSection(
            "Обзор",
            subtitle: "Сводка по очереди в текущем рабочем пространстве"
        ) {
            if AppLayout.isCompact(horizontalSizeClass) {
                VStack(spacing: AppSpacing.medium) {
                    TicketMetricCard(
                        title: "Всего",
                        value: "\(viewModel.totalTickets)",
                        systemImage: "tray.full"
                    )

                    TicketMetricCard(
                        title: "Без исполнителя",
                        value: "\(unassignedTicketsCount)",
                        systemImage: "person.crop.circle.badge.questionmark"
                    )

                    TicketMetricCard(
                        title: "На рассмотрении",
                        value: "\(reviewTicketsCount)",
                        systemImage: "clock.badge.checkmark"
                    )
                }
            } else {
                HStack(spacing: AppSpacing.medium) {
                    TicketMetricCard(
                        title: "Всего",
                        value: "\(viewModel.totalTickets)",
                        systemImage: "tray.full"
                    )

                    TicketMetricCard(
                        title: "Без исполнителя",
                        value: "\(unassignedTicketsCount)",
                        systemImage: "person.crop.circle.badge.questionmark"
                    )

                    TicketMetricCard(
                        title: "На рассмотрении",
                        value: "\(reviewTicketsCount)",
                        systemImage: "clock.badge.checkmark"
                    )
                }
            }
        }
    }

    private var filterSection: some View {
        AppCardSection(
            "Статус",
            subtitle: "Фильтр очереди по текущему состоянию"
        ) {
            Picker(
                "Статус",
                selection: Binding(
                    get: { viewModel.selectedStatusId },
                    set: { newValue in
                        Task {
                            await viewModel.applyStatusFilter(
                                newValue,
                                accessToken: appSessionStore.accessToken
                            )
                        }
                    }
                )
            ) {
                Text("Все статусы").tag(0)

                ForEach(viewModel.availableStatuses) { status in
                    Text(status.name).tag(status.id)
                }
            }
            .pickerStyle(.menu)
            .font(AppFonts.bodySemibold)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, AppSpacing.medium)
            .frame(height: AppSpacing.fieldHeight)
            .background(AppColors.fieldBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                    .stroke(AppColors.border, lineWidth: 1)
            )
        }
    }

    private var restrictedSection: some View {
        TicketEmptyStateCard(
            title: "Доступ запрещен",
            subtitle: "Эта вкладка доступна только сотрудникам поддержки и администраторам",
            message: "У вашей учетной записи нет прав для просмотра общей очереди заявок."
        )
    }

    private var unassignedTicketsCount: Int {
        viewModel.tickets.filter(\.isUnassigned).count
    }

    private var reviewTicketsCount: Int {
        viewModel.tickets.filter(\.isInReview).count
    }

    private func ticketCard(_ ticket: AppTicket) -> some View {
        AppCard {
            VStack(alignment: .leading, spacing: AppSpacing.large) {
                Group {
                    if canOpenTicketDetails(ticket) {
                        NavigationLink {
                            TicketDetailsView(ticket: ticket)
                        } label: {
                            TicketListCardContent(ticket: ticket)
                        }
                        .buttonStyle(.plain)
                    } else {
                        TicketListCardContent(ticket: ticket)
                    }
                }

                Spacer(minLength: 0)

                if canTakeTicketInProgress(ticket) {
                    AppPrimaryButton(
                        "Взять в работу",
                        isLoading: viewModel.isAssigning(ticketId: ticket.id),
                        isDisabled: viewModel.isAssigning(ticketId: ticket.id)
                    ) {
                        Task {
                            await viewModel.assignTicketToCurrentEmployee(
                                ticketId: ticket.id,
                                employeeId: currentUser?.id,
                                accessToken: appSessionStore.accessToken
                            )
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func canOpenTicketDetails(_ ticket: AppTicket) -> Bool {
        guard let currentUser else {
            return false
        }

        return currentUser.canOpenFromAllTicketsList(ticket: ticket)
    }

    private func canTakeTicketInProgress(_ ticket: AppTicket) -> Bool {
        guard let currentUser else {
            return false
        }

        return currentUser.canTakeInProgress(ticket: ticket)
    }
}
