import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var appSessionStore: AppSessionStore
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var viewModel = ProfileViewModel()
    @State private var isDeleteConfirmationPresented = false
    @State private var isPasswordVisible = false

    var body: some View {
        AppScreenContainer(
            "Профиль",
            maxContentWidth: AppSpacing.detailScreenMaxContentWidth
        ) {
            headerSection
        } content: {
            if let errorMessage = viewModel.errorMessage, !errorMessage.isEmpty {
                AppErrorCard(errorMessage)
            }

            if appSessionStore.currentUser == nil {
                AppCard {
                    AppLoadingView("Загрузка профиля...")
                        .frame(maxWidth: .infinity, minHeight: 220)
                }
            } else {
                contentSection
            }
        }
        .accessibilityIdentifier("profile.root")
        .task {
            viewModel.sync(with: appSessionStore.currentUser)
            await viewModel.loadDepartmentsIfNeeded()
        }
        .onChange(of: appSessionStore.currentUser) { _, newUser in
            viewModel.sync(with: newUser)
        }
        .alert("Удалить профиль?", isPresented: $isDeleteConfirmationPresented) {
            Button("Удалить", role: .destructive) {
                Task {
                    await viewModel.deleteProfile(accessToken: appSessionStore.accessToken) {
                        await appSessionStore.logout()
                    }
                }
            }

            Button("Отмена", role: .cancel) {
            }
        } message: {
            Text("Это действие нельзя отменить.")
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
                    .frame(maxWidth: .infinity, alignment: .topLeading)

                rightColumn
                    .frame(width: 430, alignment: .topLeading)
            }
        }
    }

    private var leftColumn: some View {
        VStack(alignment: .leading, spacing: AppLayout.sectionGap(horizontalSizeClass)) {
            personalSection
            contactSection
        }
    }

    private var rightColumn: some View {
        VStack(alignment: .leading, spacing: AppLayout.sectionGap(horizontalSizeClass)) {
            securitySection
            departmentSection
            actionsSection
        }
    }

    private var headerSection: some View {
        AppScreenHeaderCard(
            title: "Профиль",
            subtitle: "Управление личными данными",
            systemImage: "person.crop.circle"
        ) {
            ViewThatFits {
                HStack(spacing: AppSpacing.small) {
                    AppBadge(currentEmail, systemImage: "envelope")
                    AppBadge(currentDepartmentTitle, systemImage: "building.2")
                    AppBadge("Аккаунт активен", systemImage: "shield")
                }

                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    AppBadge(currentEmail, systemImage: "envelope")
                    AppBadge(currentDepartmentTitle, systemImage: "building.2")
                    AppBadge("Аккаунт активен", systemImage: "shield")
                }
            }
        }
    }

    private var personalSection: some View {
        AppCardSection(
            "Личные данные",
            subtitle: "Основная информация о пользователе",
            systemImage: "person.crop.circle"
        ) {
            if AppLayout.isCompact(horizontalSizeClass) {
                VStack(spacing: AppSpacing.medium) {
                    AppFormField("Фамилия") {
                        AppTextField("Фамилия", text: $viewModel.lastName)
                    }

                    AppFormField("Имя") {
                        AppTextField("Имя", text: $viewModel.firstName)
                    }

                    AppFormField("Отчество") {
                        AppTextField("Отчество", text: $viewModel.middleName)
                    }
                }
            } else {
                VStack(spacing: AppSpacing.medium) {
                    HStack(alignment: .top, spacing: AppSpacing.medium) {
                        AppFormField("Фамилия") {
                            AppTextField("Фамилия", text: $viewModel.lastName)
                        }

                        AppFormField("Имя") {
                            AppTextField("Имя", text: $viewModel.firstName)
                        }
                    }

                    AppFormField("Отчество") {
                        AppTextField("Отчество", text: $viewModel.middleName)
                    }
                }
            }
        }
    }

    private var contactSection: some View {
        AppCardSection(
            "Электронная почта",
            subtitle: "Адреса для входа и уведомлений",
            systemImage: "envelope"
        ) {
            VStack(spacing: AppSpacing.medium) {
                AppFormField("Основная почта") {
                    AppTextField("Основная почта", text: $viewModel.email)
                }

                AppFormField("Почта для уведомлений") {
                    AppTextField("Почта для уведомлений", text: $viewModel.secondaryEmail)
                }
            }
        }
    }

    private var securitySection: some View {
        AppCardSection(
            "Смена пароля",
            subtitle: "Оставьте поле пустым, если не хотите менять пароль",
            systemImage: "lock"
        ) {
            VStack(alignment: .leading, spacing: AppSpacing.medium) {
                AppFormField("Новый пароль") {
                    if isPasswordVisible {
                        AppTextField("Оставьте пустым", text: $viewModel.newPassword)
                    } else {
                        AppSecureField("Оставьте пустым", text: $viewModel.newPassword)
                    }
                }

                passwordVisibilityToggle
            }
        }
    }

    @ViewBuilder
    private var passwordVisibilityToggle: some View {
        Toggle(isOn: $isPasswordVisible) {
            Text("Показать пароль")
                .font(AppFonts.body)
                .foregroundStyle(AppColors.secondaryText)
        }
        #if os(macOS)
        .toggleStyle(.checkbox)
        #endif
    }

    private var departmentSection: some View {
        AppCardSection(
            "Отдел",
            subtitle: "Выберите текущий отдел пользователя",
            systemImage: "building.2"
        ) {
            if viewModel.isLoadingDepartments {
                AppLoadingView("Загрузка отделов...")
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else {
                AppMenuField(
                    "Отдел",
                    placeholder: "Не выбран",
                    items: viewModel.departments,
                    selectedId: $viewModel.selectedDepartmentId
                ) { department in
                    department.name
                }
            }
        }
    }

    private var actionsSection: some View {
        AppActionCardSection(
            "Действия",
            subtitle: "Сохранение профиля и управление текущей сессией"
        ) {
            EmptyView()
        } actions: {
            AppPrimaryButton(
                "Сохранить изменения",
                isLoading: viewModel.isSaving,
                isDisabled: viewModel.isSaving || viewModel.isDeleting || !viewModel.hasChanges
            ) {
                Task {
                    await viewModel.saveProfile(accessToken: appSessionStore.accessToken) {
                        try await appSessionStore.refreshCurrentUser()
                    }
                }
            }

            AppSecondaryButton("Выйти") {
                Task {
                    await appSessionStore.logout()
                }
            }
            .accessibilityIdentifier("profile.logoutButton")

            AppSecondaryButton(
                "Удалить профиль",
                role: .destructive
            ) {
                isDeleteConfirmationPresented = true
            }
        }
    }

    private var currentEmail: String {
        let value = viewModel.email.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? "Почта не указана" : value
    }

    private var currentDepartmentTitle: String {
        if let selectedDepartmentId = viewModel.selectedDepartmentId,
           let department = viewModel.departments.first(where: { $0.id == selectedDepartmentId }) {
            return department.name
        }

        return "Отдел не выбран"
    }
}
