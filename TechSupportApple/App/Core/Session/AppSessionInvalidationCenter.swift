import Foundation

final class AppSessionInvalidationCenter {
    static let shared = AppSessionInvalidationCenter()

    static let notificationName = Notification.Name("AppSessionInvalidationCenter.notification")

    private init() {
    }

    func notifySessionExpired(message: String? = nil) {
        var userInfo: [AnyHashable: Any] = [:]

        if let message, !message.isEmpty {
            userInfo["message"] = message
        }

        Task { @MainActor in
            NotificationCenter.default.post(
                name: Self.notificationName,
                object: nil,
                userInfo: userInfo
            )
        }
    }
}
