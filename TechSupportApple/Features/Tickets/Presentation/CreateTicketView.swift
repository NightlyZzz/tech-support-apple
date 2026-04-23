import SwiftUI

struct CreateTicketView: View {
    @EnvironmentObject private var appSessionStore: AppSessionStore
    @StateObject private var viewModel = CreateTicketViewModel()

    var body: some View {
        AppScreenContainer("Создание заявки") {
            headerSection
        } content: {
            if let errorMessage = viewModel.errorMessage, !errorMessage.isEmpty {
                AppErrorCard(errorMessage)
            }

            AppCard {
                AppSectionHeader(
                    "Новая заявка",
                    subtitle: "Заполните поля ниже, чтобы создать обращение в поддержку"
                )

                VStack(spacing: AppSpacing.medium) {
                    ticketTypePicker
                    phoneField
                    descriptionField

                    AppPrimaryButton(
                        "Создать заявку",
                        isLoading: viewModel.isCreatingTicket,
                        isDisabled: isCreateDisabled
                    ) {
                        Task {
                            let isCreated = await viewModel.createTicket(accessToken: appSessionStore.accessToken)

                            if isCreated {
                                appSessionStore.notifyTicketsChanged()
                            }
                        }
                    }
                }
            }
        }
        .task {
            await viewModel.loadTicketTypesIfNeeded(accessToken: appSessionStore.accessToken)
        }
        .onChange(of: viewModel.draftContactPhone) { _, newValue in
            let formattedValue = PhoneNumberFormatter.displayOrFormatted(newValue)

            if formattedValue != newValue {
                viewModel.draftContactPhone = formattedValue
            }
        }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            Text("Создание заявки")
                .font(AppFonts.screenTitle)
                .foregroundStyle(AppColors.primaryText)

            Text("Опишите проблему понятнее, чтобы поддержка быстрее помогла.")
                .font(AppFonts.screenSubtitle)
                .foregroundStyle(AppColors.secondaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var ticketTypePicker: some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            Text("Тип обращения")
                .font(AppFonts.fieldLabel)
                .foregroundStyle(AppColors.secondaryText)

            if viewModel.isLoadingTypes {
                HStack(spacing: AppSpacing.small) {
                    ProgressView()
                    Text("Загрузка типов заявок...")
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
            } else {
                Picker(
                    "Тип обращения",
                    selection: Binding(
                        get: { viewModel.selectedTicketTypeId ?? 0 },
                        set: { viewModel.selectedTicketTypeId = $0 }
                    )
                ) {
                    ForEach(viewModel.ticketTypes) { ticketType in
                        Text(ticketType.name).tag(ticketType.id)
                    }
                }
                .pickerStyle(.menu)
                .font(AppFonts.body)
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
    }

    @ViewBuilder
    private var phoneField: some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            Text("Контактный телефон")
                .font(AppFonts.fieldLabel)
                .foregroundStyle(AppColors.secondaryText)

            #if os(iOS)
            AppTextField(
                "+7 (999) 999-99-99",
                text: $viewModel.draftContactPhone,
                keyboardType: .phonePad
            )
            #else
            AppTextField(
                "+7 (999) 999-99-99",
                text: $viewModel.draftContactPhone
            )
            #endif
        }
    }

    private var descriptionField: some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            Text("Описание")
                .font(AppFonts.fieldLabel)
                .foregroundStyle(AppColors.secondaryText)

            TextEditor(text: $viewModel.draftDescription)
                .font(AppFonts.body)
                .padding(.horizontal, AppSpacing.small)
                .padding(.vertical, AppSpacing.small)
                .frame(minHeight: 140, maxHeight: 200)
                .background(AppColors.fieldBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppCorners.field, style: .continuous)
                        .stroke(AppColors.border, lineWidth: 1)
                )
        }
    }

    private var isCreateDisabled: Bool {
        viewModel.isCreatingTicket || viewModel.isLoadingTypes || viewModel.selectedTicketTypeId == nil
    }
}

#Preview {
    let serviceContainer = AppServiceContainer.shared

    CreateTicketView()
        .environmentObject(
            AppSessionStore(
                authService: serviceContainer.authService,
                accessTokenStore: serviceContainer.accessTokenStore,
                realtimeService: serviceContainer.makeRealtimeService()
            )
        )
}
