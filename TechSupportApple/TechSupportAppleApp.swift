import SwiftUI

@main
struct TechSupportAppleApp: App {
    @StateObject private var appSessionStore: AppSessionStore
    @StateObject private var appThemeStore: AppThemeStore

    init() {
        let serviceContainer = AppServiceContainer.shared

        _appSessionStore = StateObject(
            wrappedValue: AppSessionStore(
                authService: serviceContainer.authService,
                accessTokenStore: serviceContainer.accessTokenStore,
                realtimeService: serviceContainer.makeRealtimeService()
            )
        )

        _appThemeStore = StateObject(
            wrappedValue: AppThemeStore()
        )
    }

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(appSessionStore)
                .environmentObject(appThemeStore)
        }
    }
}
