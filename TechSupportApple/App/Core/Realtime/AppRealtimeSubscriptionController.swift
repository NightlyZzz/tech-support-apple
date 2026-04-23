import Foundation

@MainActor
final class AppRealtimeSubscriptionController {
    private let realtimeService: AppRealtimeService

    private(set) var isConnected = false

    init(realtimeService: AppRealtimeService) {
        self.realtimeService = realtimeService
    }

    func connectIfNeeded(
        accessToken: String?,
        channelName: String,
        onEvent: @escaping AppRealtimeEventHandler
    ) async throws {
        guard !isConnected else {
            return
        }

        guard let accessToken, !accessToken.isEmpty else {
            return
        }

        try await realtimeService.subscribe(
            toPrivateChannel: channelName,
            accessToken: accessToken,
            onEvent: onEvent
        )

        isConnected = true
    }

    func disconnect() {
        realtimeService.disconnect()
        isConnected = false
    }
}
