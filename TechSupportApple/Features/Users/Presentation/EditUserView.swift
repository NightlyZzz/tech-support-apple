import SwiftUI

struct EditUserView: View {
    @EnvironmentObject private var appSessionStore: AppSessionStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @StateObject private var viewModel: EditUserViewModel
    @State private var isDeleteConfirmationPresented = false

    init(userId: Int) {
        _viewModel = StateObject(
            wrappedValue: EditUserViewModel(userId: userId)
        )
    }

    var body: some View {
        AppScreenContainer(
            "Редактирование пользователя",
            maxContentWidth: AppSpacing.detailScreenMaxContentWidth
        ) {
            headerSection
        } content: {
            if let errorMessage = viewModel.errorMessage, !errorMessage.isEmpty {
                AppErrorCard(errorMessage)
            }

            if !canManageUsers {
                restrictedSection
            } else if viewModel.isLoading && viewModel.user == nil {
                AppCard {
                    AppLoadingView("Загрузка пользователя...")
                        .frame(maxWidth: .infinity, minHeight: 220)
                }
            } else {
                contentSection
            }
        }
        .task {
            guard canManageUsers else {
                return
            }

            await viewModel.loadIfNeeded(accessToken: appSessionStore.accessToken)
        }
        .onChange(of: viewModel.shouldDismiss) { _, shouldDismiss in
            if shouldDismiss {
                dismiss()
            }
        }
        .onChange(of: canManageUsers) { _, canManageUsers in
            if !canManageUsers {
                dismiss()
            }
        }
        .onDisappear {
            viewModel.disconnectRealtime()
        }
        .alert("Удалить пользователя?", isPresented: $isDeleteConfirmationPresented) {
            Button("Удалить", role: .destructive) {
                Task {
                    let isDeleted = await viewModel.deleteUser(accessToken: appSessionStore.accessToken)

                    if isDeleted {
                        dismiss()
                    }
                }
            }

            Button("Отмена", role: .cancel) {
            }
        } message: {
            Text("Это действие нельзя отменить.")
        }
    }

    private var canManageUsers: Bool {
        appSessionStore.currentUser?.canManageUsers ?? false
    }

    private var selectedRoleAppearance: AppRoleAppearance {
        AppRoleAppearance(roleId: viewModel.selectedRoleId)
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
                    .frame(width: 380, alignment: .topLeading)
            }
        }
    }

    private var leftColumn: some View {
        VStack(alignment: .leading, spacing: AppLayout.sectionGap(horizontalSizeClass)) {
            personalSection
            contactSection
            securitySection
        }
    }

    private var rightColumn: some View {
        VStack(alignment: .leading, spacing: AppLayout.sectionGap(horizontalSizeClass)) {
            assignmentsSection
            actionsSection
        }
    }

    private var headerSection: some View {
        AppScreenHeaderCard(
            title: "Редактирование пользователя",
            subtitle: "Обновление профиля, роли и настроек отдела",
            systemImage: "slider.horizontal.3"
        ) {
            ViewThatFits {
                HStack(spacing: AppSpacing.small) {
                    roleInfoBadge
                    departmentInfoBadge
                }

                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    roleInfoBadge
                    departmentInfoBadge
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
        }
    }

    private var contactSection: some View {
        AppCardSection(
            "Электронная почта",
            subtitle: "Основной и дополнительный адрес",
            systemImage: "envelope"
        ) {
            VStack(spacing: AppSpacing.medium) {
                AppFormField("Основная почта") {
                    AppTextField("Основная почта", text: $viewModel.email)
                }

                AppFormField("Дополнительная почта") {
                    AppTextField("Дополнительная почта", text: $viewModel.secondaryEmail)
                }
            }
        }
    }

    private var assignmentsSection: some View {
        AppCardSection(
            "Назначения",
            subtitle: "Настройка отдела и роли",
            systemImage: "building.2"
        ) {
            VStack(spacing: AppSpacing.medium) {
                AppMenuField(
                    "Отдел",
                    placeholder: "Не выбран",
                    items: viewModel.departments,
                    selectedId: $viewModel.selectedDepartmentId
                ) { department in
                    department.name
                }

                AppMenuField(
                    "Роль",
                    placeholder: "Не выбрана",
                    items: viewModel.roles,
                    selectedId: $viewModel.selectedRoleId
                ) { role in
                    role.name
                }
            }
        }
    }

    private var securitySection: some View {
        AppCardSection(
            "Безопасность",
            subtitle: "Необязательная смена пароля",
            systemImage: "lock"
        ) {
            VStack(spacing: AppSpacing.medium) {
                AppFormField("Новый пароль") {
                    AppSecureField("Новый пароль", text: $viewModel.newPassword)
                }
            }
        }
    }

    private var actionsSection: some View {
        AppActionCardSection(
            "Действия",
            subtitle: "Сохранение изменений или удаление пользователя"
        ) {
            ViewThatFits {
                HStack(spacing: AppSpacing.small) {
                    statusBadge

                    if viewModel.isSaving {
                        savingBadge
                    }
                }

                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    statusBadge

                    if viewModel.isSaving {
                        savingBadge
                    }
                }
            }
        } actions: {
            AppPrimaryButton(
                "Сохранить изменения",
                isLoading: viewModel.isSaving,
                isDisabled: viewModel.isSaving || viewModel.isDeleting || !viewModel.hasChanges
            ) {
                Task {
                    await viewModel.saveChanges(accessToken: appSessionStore.accessToken)
                }
            }

            AppSecondaryButton(
                "Удалить пользователя",
                role: .destructive
            ) {
                isDeleteConfirmationPresented = true
            }
        }
    }

    private var statusBadge: some View {
        AppBadge(
            viewModel.hasChanges ? "Есть несохраненные изменения" : "Изменений нет",
            textColor: viewModel.hasChanges ? AppColors.warning : AppColors.secondaryText,
            backgroundColor: viewModel.hasChanges ? AppColors.warningSoft : AppColors.elevatedCardBackground
        )
    }

    private var savingBadge: some View {
        AppBadge(
            "Сохранение...",
            textColor: AppColors.accent,
            backgroundColor: AppColors.accentSoft
        )
    }

    private var restrictedSection: some View {
        AppCardSection(
            "Доступ запрещен",
            subtitle: "Этот экран доступен только администраторам"
        ) {
            Text("У вашей учетной записи больше нет прав для редактирования пользователей.")
                .font(AppFonts.body)
                .foregroundStyle(AppColors.secondaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var roleInfoBadge: some View {
        AppBadge(
            selectedRoleName,
            systemImage: selectedRoleAppearance.systemImage,
            textColor: selectedRoleAppearance.textColor,
            backgroundColor: selectedRoleAppearance.backgroundColor,
            borderColor: selectedRoleAppearance.borderColor
        )
    }

    private var departmentInfoBadge: some View {
        AppBadge(
            selectedDepartmentName,
            systemImage: "building.2",
            textColor: AppColors.primaryText,
            backgroundColor: AppColors.elevatedCardBackground,
            borderColor: AppColors.border
        )
    }

    private var selectedDepartmentName: String {
        if let selectedDepartmentId = viewModel.selectedDepartmentId,
           let department = viewModel.departments.first(where: { $0.id == selectedDepartmentId }) {
            return department.name
        }

        return "Отдел не выбран"
    }

    private var selectedRoleName: String {
        if let selectedRoleId = viewModel.selectedRoleId,
           let role = viewModel.roles.first(where: { $0.id == selectedRoleId }) {
            return role.name
        }

        return "Роль не выбрана"
    }
}
