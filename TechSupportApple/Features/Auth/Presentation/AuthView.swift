import SwiftUI
import Combine

struct AuthView: View {
    @EnvironmentObject private var appSessionStore: AppSessionStore
    @StateObject private var viewModel: AuthViewModel

    init() {
        _viewModel = StateObject(
            wrappedValue: AuthViewModel(
                departmentLookupService: AppServiceContainer.shared.departmentLookupService
            )
        )
    }

    var body: some View {
        AppScreenContainer("Авторизация") {
            headerSection
        } content: {
            modePickerSection
            credentialsSection

            if viewModel.authMode == .register {
                registrationSection
            }

            if let errorMessage = viewModel.errorMessage, !errorMessage.isEmpty {
                AppErrorCard(errorMessage)
            }

            submitSection

            if isUITesting {
                testingQuickActionsSection
            }
        }
        .accessibilityIdentifier("auth.root")
        .task {
            await viewModel.handleModeChange()
        }
        .onChange(of: viewModel.authMode) { _, _ in
            Task {
                await viewModel.handleModeChange()
            }
        }
    }

    private var isUITesting: Bool {
        ProcessInfo.processInfo.arguments.contains("--ui-testing")
    }

    private var headerSection: some View {
        AppCard {
            HStack(alignment: .top, spacing: AppSpacing.large) {
                AppSectionIcon(systemImage: "lock.shield")

                VStack(alignment: .leading, spacing: AppSpacing.small) {
                    Text("Техподдержка")
                        .font(AppFonts.screenTitle)
                        .foregroundStyle(AppColors.primaryText)

                    Text(
                        viewModel.authMode == .login
                        ? "Войдите, чтобы продолжить работу"
                        : "Создайте аккаунт для доступа к системе"
                    )
                    .font(AppFonts.screenSubtitle)
                    .foregroundStyle(AppColors.secondaryText)
                }

                Spacer()
            }
        }
    }

    private var modePickerSection: some View {
        AppCard {
            HStack(spacing: AppSpacing.small) {
                authModeButton(
                    title: AuthMode.login.title,
                    mode: .login,
                    accessibilityIdentifier: "auth.mode.loginButton"
                )

                authModeButton(
                    title: AuthMode.register.title,
                    mode: .register,
                    accessibilityIdentifier: "auth.mode.registerButton"
                )
            }
        }
    }

    private func authModeButton(
        title: String,
        mode: AuthMode,
        accessibilityIdentifier: String
    ) -> some View {
        Button {
            viewModel.authMode = mode
        } label: {
            Text(title)
                .font(AppFonts.body)
                .foregroundStyle(
                    viewModel.authMode == mode
                    ? AppColors.primaryText
                    : AppColors.secondaryText
                )
                .frame(maxWidth: .infinity)
                .frame(height: AppSpacing.fieldHeight)
                .background(
                    viewModel.authMode == mode
                    ? AppColors.fieldBackground
                    : AppColors.cardBackground
                )
                .clipShape(
                    RoundedRectangle(
                        cornerRadius: AppCorners.field,
                        style: .continuous
                    )
                )
                .overlay(
                    RoundedRectangle(
                        cornerRadius: AppCorners.field,
                        style: .continuous
                    )
                    .stroke(
                        viewModel.authMode == mode
                        ? AppColors.accent
                        : AppColors.border,
                        lineWidth: 1
                    )
                )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(accessibilityIdentifier)
    }

    private var credentialsSection: some View {
        AppCard {
            AppSectionHeader("Данные для входа")

            VStack(spacing: AppSpacing.small) {
                emailField

                AppFormField("Пароль") {
                    AppSecureField("Пароль", text: $viewModel.password)
                        .accessibilityIdentifier("auth.passwordField")
                }
            }
        }
    }

    private var registrationSection: some View {
        AppCard {
            AppSectionHeader("Личные данные")

            VStack(spacing: AppSpacing.small) {
                AppFormField("Имя") {
                    AppTextField("Имя", text: $viewModel.firstName)
                        .accessibilityIdentifier("auth.firstNameField")
                }

                AppFormField("Фамилия") {
                    AppTextField("Фамилия", text: $viewModel.lastName)
                        .accessibilityIdentifier("auth.lastNameField")
                }

                AppFormField("Отчество") {
                    AppTextField("Отчество", text: $viewModel.middleName)
                        .accessibilityIdentifier("auth.middleNameField")
                }

                departmentPickerSection
            }
        }
    }

    private var departmentPickerSection: some View {
        Group {
            if viewModel.isDepartmentsLoading {
                AppFormField("Отдел") {
                    HStack(spacing: AppSpacing.small) {
                        ProgressView()

                        Text("Загрузка отделов...")
                            .font(AppFonts.body)
                            .foregroundStyle(AppColors.secondaryText)
                    }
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
            } else {
                AppMenuField(
                    "Отдел",
                    items: viewModel.departments,
                    selectedId: $viewModel.selectedDepartmentId
                ) { department in
                    department.name
                }
                .accessibilityIdentifier("auth.departmentField")
            }
        }
    }

    private var submitSection: some View {
        AppPrimaryButton(
            viewModel.authMode.submitTitle,
            isLoading: viewModel.isLoading,
            isDisabled: isSubmitDisabled
        ) {
            Task {
                await viewModel.submit(using: appSessionStore)
            }
        }
        .accessibilityIdentifier("auth.submitButton")
    }

    private var testingQuickActionsSection: some View {
        AppCard {
            AppSectionHeader("UI Testing")

            VStack(spacing: AppSpacing.small) {
                AppPrimaryButton("Тестовый вход") {
                    Task {
                        try? await appSessionStore.login(
                            email: "user@example.com",
                            password: "password123",
                            deviceName: "UI Tests"
                        )
                    }
                }
                .accessibilityIdentifier("auth.testing.loginButton")

                AppPrimaryButton("Тестовая регистрация") {
                    Task {
                        try? await appSessionStore.register(
                            email: "new@example.com",
                            password: "password123",
                            firstName: "Ivan",
                            lastName: "Ivanov",
                            middleName: "Ivanovich",
                            departmentId: 1,
                            deviceName: "UI Tests"
                        )
                    }
                }
                .accessibilityIdentifier("auth.testing.registerButton")
            }
        }
    }

    private var isSubmitDisabled: Bool {
        if viewModel.isLoading {
            return true
        }

        if viewModel.authMode == .register {
            return viewModel.isDepartmentsLoading || viewModel.selectedDepartmentId == nil
        }

        return false
    }

    @ViewBuilder
    private var emailField: some View {
        AppFormField("Электронная почта") {
            #if os(iOS)
            AppTextField(
                "Электронная почта",
                text: $viewModel.email,
                keyboardType: .emailAddress
            )
            .accessibilityIdentifier("auth.emailField")
            #else
            AppTextField(
                "Электронная почта",
                text: $viewModel.email
            )
            .accessibilityIdentifier("auth.emailField")
            #endif
        }
    }
}
