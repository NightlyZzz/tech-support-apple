import SwiftUI

struct AppAuthorizedAreaView: View {
    @EnvironmentObject private var appSessionStore: AppSessionStore
    @State private var selectedSection: AppAuthorizedSection = ProcessInfo.processInfo.arguments.contains("--ui-testing-open-profile")
        ? .profile
        : .myTickets

    var body: some View {
        TabView(selection: $selectedSection) {
            ForEach(availableSections) { section in
                destinationView(for: section)
                    .tabItem {
                        Label(section.title, systemImage: section.systemImage)
                            .accessibilityIdentifier("authorized.tab.\(section.rawValue)")
                    }
                    .tag(section)
            }
        }
        .overlay(alignment: .topLeading) {
            testingAccessMarkers
        }
        .id(availableSectionIds.joined(separator: "|"))
        .onAppear {
            syncSelectedSection()
        }
        .onChange(of: availableSectionIds) { _, _ in
            syncSelectedSection()
        }
    }

    private var availableSections: [AppAuthorizedSection] {
        AppAuthorizedSection.availableSections(for: appSessionStore.currentUser)
    }

    private var availableSectionIds: [String] {
        availableSections.map(\.rawValue)
    }

    private var testingAccessMarkers: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(availableSections) { section in
                Text(section.accessibilityIdentifier)
                    .font(.system(size: 12))
                    .foregroundStyle(.clear)
                    .frame(width: 24, height: 24)
                    .background(Color.white.opacity(0.001))
                    .accessibilityIdentifier(section.accessibilityIdentifier)
                    .accessibilityLabel(section.accessibilityIdentifier)
            }
        }
        .padding(.leading, 8)
        .padding(.top, 8)
        .allowsHitTesting(false)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private func destinationView(for section: AppAuthorizedSection) -> some View {
        switch section {
        case .myTickets:
            TicketsView()
        case .createTicket:
            CreateTicketView()
        case .allTickets:
            AllTicketsView()
        case .users:
            UsersView()
        case .settings:
            SettingsView()
        case .profile:
            ProfileView()
        }
    }

    private func syncSelectedSection() {
        guard let firstSection = availableSections.first else {
            return
        }

        if !availableSections.contains(selectedSection) {
            selectedSection = firstSection
        }
    }
}

#Preview {
    let serviceContainer = AppServiceContainer.shared

    AppAuthorizedAreaView()
        .environmentObject(
            AppSessionStore(
                authService: serviceContainer.authService,
                accessTokenStore: serviceContainer.accessTokenStore,
                realtimeService: serviceContainer.makeRealtimeService()
            )
        )
        .environmentObject(AppThemeStore())
}
