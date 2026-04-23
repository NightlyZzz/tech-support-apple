import Foundation

typealias AppRealtimeEventHandler = @MainActor @Sendable (String, String) -> Void

@MainActor
protocol AppRealtimeService: AnyObject {
    func subscribe(
        toPrivateChannel channelName: String,
        accessToken: String,
        onEvent: @escaping AppRealtimeEventHandler
    ) async throws

    func disconnect()
}

extension ReverbRealtimeService: AppRealtimeService {
}
