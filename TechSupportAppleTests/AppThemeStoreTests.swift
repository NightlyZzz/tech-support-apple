import XCTest
import SwiftUI
@testable import TechSupportApple

@MainActor
final class AppThemeStoreTests: XCTestCase {
    func test_default_theme_mode_is_system() {
        let suiteName = "AppThemeStoreTests.default.\(UUID().uuidString)"
        let userDefaults = UserDefaults(suiteName: suiteName)!

        userDefaults.removePersistentDomain(forName: suiteName)

        let store = AppThemeStore(userDefaults: userDefaults)

        XCTAssertEqual(store.selectedMode, .system)
        XCTAssertNil(store.preferredColorScheme)
    }

    func test_selected_theme_mode_is_persisted() {
        let suiteName = "AppThemeStoreTests.persist.\(UUID().uuidString)"
        let userDefaults = UserDefaults(suiteName: suiteName)!

        userDefaults.removePersistentDomain(forName: suiteName)

        let store = AppThemeStore(userDefaults: userDefaults)
        store.selectedMode = .light

        let restoredStore = AppThemeStore(userDefaults: userDefaults)

        XCTAssertEqual(restoredStore.selectedMode, .light)
        XCTAssertEqual(restoredStore.preferredColorScheme, .light)
    }
}
