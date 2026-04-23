import SwiftUI
import Combine

struct UsersView: View {
    @EnvironmentObject private var appSessionStore: AppSessionStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var viewModel = UsersViewModel()
    @SceneStorage("users.searchQuery") private var persistedSearchQuery = ""

    private var gridColumns: [GridItem] {
        AppLayout.adaptiveColumns(horizontalSizeClass)
    }

    var body: some View {
        AppScreenContainer("Пользователи", maxContentWidth: AppSpacing.detailScreenMaxContentWidth) {
            headerSection
        } content: {
            if canManageUsers {
                if let errorMessage = viewModel.errorMessage, !errorMessage.isEmpty {
                    AppErrorCard(errorMessage)
                }

                searchSection

                if viewModel.isLoading && viewModel.users.isEmpty {
                    AppCard {
                        AppLoadingView("Загрузка пользователей...")
                            .frame(maxWidth: .infinity, minHeight: 220)
                    }
                } else if shouldShowLoadErrorState {
                    loadErrorSection
                } else if viewModel.users.isEmpty {
                    emptyStateSection
                } else {
                    VStack(alignment: .leading, spacing: AppSpacing.large) {
                        usersSection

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
                }
            } else {
                restrictedSection
            }
        }
        .task {
            guard canManageUsers else {
                return
            }

            if viewModel.searchQuery != persistedSearchQuery {
                viewModel.searchQuery = persistedSearchQuery
            }

            await viewModel.loadUsersIfNeeded(accessToken: appSessionStore.accessToken)
        }
        .onChange(of: viewModel.searchQuery) { _, newValue in
            persistedSearchQuery = newValue
            viewModel.scheduleSearch(accessToken: appSessionStore.accessToken)
        }
        .onDisappear {
            viewModel.disconnectRealtime()
        }
    }

    private var canManageUsers: Bool {
        appSessionStore.currentUser?.canManageUsers ?? false
    }

    private var currentUserId: Int? {
        appSessionStore.currentUser?.id
    }

    private var shouldShowLoadErrorState: Bool {
        !viewModel.isLoading
        && viewModel.users.isEmpty
        && !(viewModel.errorMessage?.isEmpty ?? true)
    }

    private var headerSection: some View {
        AppScreenHeaderCard(
            title: "Пользователи",
            subtitle: "Список сотрудников и пользователей.",
            systemImage: "person.2"
        ) {
            ViewThatFits {
                HStack(spacing: AppSpacing.small) {
                    AppBadge("\(viewModel.totalUsers) пользователей")
                    AppBadge("Управление аккаунтами")
                }

                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    AppBadge("\(viewModel.totalUsers) пользователей")
                    AppBadge("Управление аккаунтами")
                }
            }
        }
    }

    private var searchSection: some View {
        AppCard {
            HStack(spacing: AppSpacing.medium) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppColors.secondaryText)

                AppTextField("Поиск по ФИО", text: $viewModel.searchQuery)

                if viewModel.hasActiveSearch {
                    Button {
                        Task {
                            await viewModel.clearSearch(accessToken: appSessionStore.accessToken)
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(AppColors.secondaryText)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var usersSection: some View {
        LazyVGrid(columns: gridColumns, spacing: AppSpacing.large) {
            ForEach(viewModel.users) { user in
                NavigationLink {
                    EditUserView(userId: user.id)
                } label: {
                    userCard(user)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var emptyStateSection: some View {
        AppCardSection(
            "Пользователи не найдены",
            subtitle: "По текущему запросу ничего не найдено"
        ) {
            Text("Попробуйте изменить поисковый запрос.")
                .font(AppFonts.body)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var loadErrorSection: some View {
        AppCardSection(
            "Не удалось загрузить пользователей",
            subtitle: "Произошла ошибка при получении данных"
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.medium) {
                Text(viewModel.errorMessage ?? "Не удалось загрузить пользователей")
                    .font(AppFonts.body)
                    .foregroundStyle(AppColors.secondaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)

                AppPrimaryButton("Повторить") {
                    Task {
                        await viewModel.refreshUsers(accessToken: appSessionStore.accessToken)
                    }
                }
            }
        }
    }

    private var restrictedSection: some View {
        AppCardSection(
            "Доступ запрещен",
            subtitle: "Эта вкладка доступна только администраторам"
        ) {
            Text("У вашей учетной записи нет прав для просмотра списка пользователей.")
                .font(AppFonts.body)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func userCard(_ user: AppUser) -> some View {
        let roleAppearance = AppRoleAppearance(roleId: user.roleId)

        return AppCard {
            HStack(alignment: .top, spacing: AppSpacing.medium) {
                avatarView(for: user, appearance: roleAppearance)

                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    Text(user.fullName)
                        .font(AppFonts.cardHeadline)
                        .foregroundStyle(AppColors.primaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Text(user.departmentName ?? "Отдел не выбран")
                        .font(AppFonts.body)
                        .foregroundStyle(AppColors.secondaryText)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    Spacer(minLength: 0)

                    ViewThatFits {
                        HStack(spacing: AppSpacing.small) {
                            roleBadge(for: user, appearance: roleAppearance)

                            if isCurrentUser(user) {
                                currentUserBadge
                            }
                        }

                        VStack(alignment: .leading, spacing: AppSpacing.small) {
                            roleBadge(for: user, appearance: roleAppearance)

                            if isCurrentUser(user) {
                                currentUserBadge
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .frame(maxWidth: .infinity, minHeight: 136, alignment: .topLeading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .overlay(
            RoundedRectangle(cornerRadius: AppCorners.card, style: .continuous)
                .stroke(roleAppearance.borderColor, lineWidth: 1.25)
        )
    }

    private func avatarView(
        for user: AppUser,
        appearance: AppRoleAppearance
    ) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                .fill(appearance.backgroundColor)

            Text(userInitials(for: user))
                .font(AppFonts.bodySemibold)
                .foregroundStyle(appearance.textColor)
        }
        .frame(width: 52, height: 52)
    }

    private func roleBadge(
        for user: AppUser,
        appearance: AppRoleAppearance
    ) -> some View {
        AppBadge(
            user.roleName ?? "Неизвестно",
            systemImage: appearance.systemImage,
            textColor: appearance.textColor,
            backgroundColor: appearance.backgroundColor,
            borderColor: appearance.borderColor
        )
    }

    private var currentUserBadge: some View {
        AppBadge(
            "Вы",
            systemImage: "person",
            textColor: AppColors.primaryText,
            backgroundColor: AppColors.elevatedCardBackground
        )
    }

    private func isCurrentUser(_ user: AppUser) -> Bool {
        currentUserId == user.id
    }

    private func userInitials(for user: AppUser) -> String {
        let lastNameInitial = String(user.lastName.prefix(1))
        let firstNameInitial = String(user.firstName.prefix(1))
        let initials = lastNameInitial + firstNameInitial
        return initials.isEmpty ? "П" : initials.uppercased()
    }
}
