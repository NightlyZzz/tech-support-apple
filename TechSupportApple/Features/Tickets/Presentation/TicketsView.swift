import SwiftUI

struct TicketsView: View {
    @EnvironmentObject private var appSessionStore: AppSessionStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var viewModel = TicketsViewModel()

    private var gridColumns: [GridItem] {
        AppLayout.adaptiveColumns(horizontalSizeClass)
    }

    var body: some View {
        AppScreenContainer("Мои заявки", maxContentWidth: AppSpacing.detailScreenMaxContentWidth) {
            headerSection
        } content: {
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
                listTitle: "Список заявок",
                listSubtitle: "Ваши текущие обращения в поддержку"
            ) {
                VStack(alignment: .leading, spacing: AppSpacing.large) {
                    LazyVGrid(columns: gridColumns, spacing: AppSpacing.large) {
                        ForEach(viewModel.tickets) { ticket in
                            NavigationLink {
                                TicketDetailsView(ticket: ticket)
                            } label: {
                                AppCard {
                                    TicketListCardContent(ticket: ticket)
                                }
                            }
                            .buttonStyle(.plain)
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
                    title: "Заявок пока нет",
                    subtitle: "Здесь будут отображаться ваши обращения",
                    message: "Создайте первую заявку во вкладке создания заявки."
                )
            }
        }
        .task(id: appSessionStore.ticketsRefreshToken) {
            await viewModel.loadTicketsIfNeeded(
                accessToken: appSessionStore.accessToken,
                currentUserId: appSessionStore.currentUser?.id
            )
        }
        .onDisappear {
            viewModel.disconnectRealtime()
        }
    }

    private var headerSection: some View {
        AppScreenHeaderCard(
            title: "Мои заявки",
            subtitle: "Список ваших текущих обращений в техническую поддержку.",
            systemImage: "doc.text.magnifyingglass"
        ) {
            ViewThatFits {
                HStack(spacing: AppSpacing.small) {
                    AppBadge("\(viewModel.totalTickets) шт.")
                    AppBadge("Личные обращения")
                }

                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    AppBadge("\(viewModel.totalTickets) шт.")
                    AppBadge("Личные обращения")
                }
            }
        }
    }

    private var summarySection: some View {
        AppCardSection(
            "Обзор",
            subtitle: "Краткая сводка по вашим текущим обращениям"
        ) {
            if AppLayout.isCompact(horizontalSizeClass) {
                VStack(spacing: AppSpacing.medium) {
                    TicketMetricCard(
                        title: "Всего",
                        value: "\(viewModel.totalTickets)",
                        systemImage: "tray.full"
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
            subtitle: "Текущее состояние ваших заявок"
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

    private var reviewTicketsCount: Int {
        viewModel.tickets.filter(\.isInReview).count
    }
}
