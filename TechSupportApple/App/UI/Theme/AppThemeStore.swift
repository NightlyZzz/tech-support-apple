import SwiftUI
import Combine

@MainActor
final class AppThemeStore: ObservableObject {
    @Published var selectedMode: AppThemeMode {
        didSet {
            userDefaults.set(selectedMode.rawValue, forKey: storageKey)
        }
    }

    var preferredColorScheme: ColorScheme? {
        selectedMode.colorScheme
    }

    private let userDefaults: UserDefaults
    private let storageKey = "app_theme_mode"

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults

        let storedValue = userDefaults.string(forKey: storageKey)
        self.selectedMode = AppThemeMode(rawValue: storedValue ?? "") ?? .system
    }
}
