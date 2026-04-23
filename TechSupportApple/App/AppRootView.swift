import SwiftUI
import Combine

struct AppRootView: View {
    @EnvironmentObject private var appSessionStore: AppSessionStore
    @EnvironmentObject private var appThemeStore: AppThemeStore

    private let testingConfiguration = AppTestingConfiguration()

    var body: some View {
        contentView
            .preferredColorScheme(appThemeStore.preferredColorScheme)
            .task {
                await appSessionStore.bootstrap()
            }
            .overlay(alignment: .topTrailing) {
                AppToastOverlay()
                    .padding(.top, 16)
                    .padding(.trailing, 16)
            }
    }

    @ViewBuilder
    private var contentView: some View {
        switch appSessionStore.sessionState {
        case .loading:
            AppLoadingView("Подготовка сессии...")
                .accessibilityIdentifier("session.loading")
        case .unauthorized:
            AuthView()
                .accessibilityIdentifier("auth.root")
        case .authorized:
            if testingConfiguration.opensForeignTicketDetails {
                TicketDetailsView(ticket: unauthorizedTestingTicket)
                    .accessibilityIdentifier("ticketDetails.testing.foreign")
            } else {
                AppAuthorizedAreaView()
                    .accessibilityIdentifier("authorized.root")
            }
        }
    }

    private var unauthorizedTestingTicket: AppTicket {
        AppTestingFixtures.makeTestingTicket(
            id: 999,
            description: "Чужая заявка",
            senderId: 901,
            employeeId: 902,
            statusId: 2,
            statusName: "На рассмотрении",
            senderName: "Другой пользователь",
            employeeName: "Другой сотрудник"
        )
    }
}

#Preview {
    let serviceContainer = AppServiceContainer.shared

    AppRootView()
        .environmentObject(
            AppSessionStore(
                authService: serviceContainer.authService,
                accessTokenStore: serviceContainer.accessTokenStore,
                realtimeService: serviceContainer.makeRealtimeService()
            )
        )
        .environmentObject(AppThemeStore())
}
