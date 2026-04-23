import Foundation

@MainActor
final class ReverbRealtimeService {
    private let appEnvironment: AppEnvironment
    private let urlSession: URLSession
    private let jsonEncoder = JSONEncoder()
    private let jsonDecoder: JSONDecoder
    private let errorMapper = APIErrorMapper()
    private let sessionInvalidationCenter: AppSessionInvalidationCenter

    private var webSocketTask: URLSessionWebSocketTask?
    private var socketIdentifier: String?
    private var accessToken: String?
    private var subscriptions: [String: ReverbSubscription] = [:]
    private var isReceiveLoopRunning = false
    private var reconnectTask: Task<Void, Never>?

    init(
        appEnvironment: AppEnvironment,
        urlSession: URLSession = .shared,
        sessionInvalidationCenter: AppSessionInvalidationCenter? = nil
    ) {
        self.appEnvironment = appEnvironment
        self.urlSession = urlSession
        self.sessionInvalidationCenter = sessionInvalidationCenter ?? AppSessionInvalidationCenter.shared

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        self.jsonDecoder = decoder
    }

    func subscribe(
        toPrivateChannel channelName: String,
        accessToken: String,
        onEvent: @escaping AppRealtimeEventHandler
    ) async throws {
        self.accessToken = accessToken

        let protocolChannelName = makeProtocolChannelName(from: channelName)

        subscriptions[protocolChannelName] = ReverbSubscription(
            onEvent: onEvent
        )

        cancelReconnectTask()

        do {
            try await connectIfNeeded(accessToken: accessToken)

            if socketIdentifier != nil {
                try await authorizeAndSubscribe(to: protocolChannelName)
            }
        } catch {
            let mappedError = mapRealtimeError(error)
            handleRealtimeFailure(mappedError, shouldScheduleReconnect: true)
            throw mappedError
        }
    }

    func disconnect() {
        disconnect(clearSubscriptions: true)
    }

    private func connectIfNeeded(accessToken: String) async throws {
        guard webSocketTask == nil else {
            return
        }

        self.accessToken = accessToken

        let task = urlSession.webSocketTask(with: try appEnvironment.reverbWebSocketURL())
        webSocketTask = task
        task.resume()

        startReceiveLoop()
    }

    private func startReceiveLoop() {
        guard !isReceiveLoopRunning, let task = webSocketTask else {
            return
        }

        isReceiveLoopRunning = true

        Task { [weak self] in
            await self?.receiveLoop(using: task)
        }
    }

    private func receiveLoop(using task: URLSessionWebSocketTask) async {
        while webSocketTask === task {
            do {
                let text = try await receiveText(using: task)
                try await handleIncomingText(text)
            } catch {
                let mappedError = mapRealtimeError(error)
                handleRealtimeFailure(
                    mappedError,
                    shouldScheduleReconnect: shouldReconnect(after: mappedError)
                )
                break
            }
        }

        if webSocketTask === task {
            clearConnectionState()
        }
    }

    private func receiveText(using task: URLSessionWebSocketTask) async throws -> String {
        let message = try await task.receive()

        switch message {
        case .string(let text):
            return text
        case .data(let data):
            return String(decoding: data, as: UTF8.self)
        @unknown default:
            throw APIError.transportError("Unsupported Reverb message type")
        }
    }

    private func handleIncomingText(_ text: String) async throws {
        let object = try makeEventObject(from: text)
        let eventName = try makeEventName(from: object)

        if try await handleInternalEvent(eventName: eventName, object: object) {
            return
        }

        guard let channelName = object["channel"] as? String else {
            return
        }

        guard let subscription = subscriptions[channelName] else {
            return
        }

        let payload = makePayloadString(from: object["data"])
        subscription.onEvent(eventName, payload)
    }

    private func handleInternalEvent(
        eventName: String,
        object: [String: Any]
    ) async throws -> Bool {
        switch eventName {
        case "pusher:connection_established":
            try await handleConnectionEstablished(object["data"])
            return true
        case "pusher:ping":
            try await sendPong()
            return true
        case "pusher:pong":
            return true
        case "pusher_internal:subscription_succeeded":
            return true
        case "pusher:error":
            throw APIError.transportError(extractPusherErrorMessage(from: object["data"]))
        default:
            return false
        }
    }

    private func handleConnectionEstablished(_ rawData: Any?) async throws {
        socketIdentifier = try extractSocketIdentifier(from: rawData)

        for channelName in subscriptions.keys.sorted() {
            try await authorizeAndSubscribe(to: channelName)
        }
    }

    private func extractSocketIdentifier(from rawData: Any?) throws -> String {
        let payloadString = makePayloadString(from: rawData)

        guard let payloadData = payloadString.data(using: .utf8) else {
            throw APIError.transportError("Invalid Reverb connection payload")
        }

        guard
            let payloadObject = try JSONSerialization.jsonObject(with: payloadData) as? [String: Any],
            let socketId = payloadObject["socket_id"] as? String,
            !socketId.isEmpty
        else {
            throw APIError.transportError("Unable to read Reverb socket identifier")
        }

        return socketId
    }

    private func authorizeAndSubscribe(to protocolChannelName: String) async throws {
        guard let socketIdentifier else {
            throw APIError.transportError("Unable to read Reverb socket identifier")
        }

        guard let accessToken, !accessToken.isEmpty else {
            throw APIError.missingAuthenticationData
        }

        let request = try makeAuthorizationRequest(
            socketIdentifier: socketIdentifier,
            protocolChannelName: protocolChannelName,
            accessToken: accessToken
        )

        do {
            let (data, response) = try await urlSession.data(for: request)
            let httpResponse = try makeHTTPResponse(from: response)

            guard (200...299).contains(httpResponse.statusCode) else {
                throw errorMapper.mapResponseError(
                    statusCode: httpResponse.statusCode,
                    data: data
                )
            }

            let authorizationResponse = try jsonDecoder.decode(
                ReverbAuthorizationResponse.self,
                from: data
            )

            try await send(
                ReverbOutgoingMessage(
                    event: "pusher:subscribe",
                    data: ReverbSubscribePayload(
                        auth: authorizationResponse.auth,
                        channel: protocolChannelName,
                        channelData: authorizationResponse.channelData
                    )
                )
            )
        } catch let apiError as APIError {
            throw apiError
        } catch {
            throw mapRealtimeError(error)
        }
    }

    private func makeAuthorizationRequest(
        socketIdentifier: String,
        protocolChannelName: String,
        accessToken: String
    ) throws -> URLRequest {
        var request = URLRequest(url: appEnvironment.broadcastingAuthURL())
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        request.httpBody = try jsonEncoder.encode(
            ReverbAuthorizationRequest(
                socketId: socketIdentifier,
                channelName: protocolChannelName
            )
        )

        return request
    }

    private func makeHTTPResponse(from response: URLResponse) throws -> HTTPURLResponse {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        return httpResponse
    }

    private func sendPong() async throws {
        try await send(
            ReverbOutgoingMessage(
                event: "pusher:pong",
                data: EmptyRealtimePayload()
            )
        )
    }

    private func send<Payload: Encodable>(_ message: ReverbOutgoingMessage<Payload>) async throws {
        guard let webSocketTask else {
            throw APIError.transportError("Reverb connection is inactive")
        }

        let data = try jsonEncoder.encode(message)
        let text = String(decoding: data, as: UTF8.self)

        try await webSocketTask.send(.string(text))
    }

    private func disconnect(clearSubscriptions: Bool) {
        cancelReconnectTask()
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        clearConnectionState()

        if clearSubscriptions {
            accessToken = nil
            subscriptions.removeAll()
        }
    }

    private func clearConnectionState() {
        webSocketTask = nil
        socketIdentifier = nil
        isReceiveLoopRunning = false
    }

    private func handleRealtimeFailure(
        _ error: APIError,
        shouldScheduleReconnect: Bool
    ) {
        if error.isAuthorizationFailure {
            disconnect(clearSubscriptions: true)
            sessionInvalidationCenter.notifySessionExpired(message: error.errorDescription)
            return
        }

        clearConnectionState()

        if shouldScheduleReconnect {
            scheduleReconnectIfNeeded()
        }
    }

    private func shouldReconnect(after error: APIError) -> Bool {
        switch error {
        case .cancelled, .missingAuthenticationData, .invalidConfiguration:
            return false
        case .unauthorized, .forbidden:
            return false
        default:
            return true
        }
    }

    private func scheduleReconnectIfNeeded() {
        guard reconnectTask == nil else {
            return
        }

        guard !subscriptions.isEmpty else {
            return
        }

        guard let accessToken, !accessToken.isEmpty else {
            return
        }

        reconnectTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            await self?.performReconnectIfNeeded()
        }
    }

    private func performReconnectIfNeeded() async {
        reconnectTask = nil

        guard webSocketTask == nil else {
            return
        }

        guard !subscriptions.isEmpty else {
            return
        }

        guard let accessToken, !accessToken.isEmpty else {
            return
        }

        do {
            try await connectIfNeeded(accessToken: accessToken)
        } catch {
            let mappedError = mapRealtimeError(error)
            handleRealtimeFailure(
                mappedError,
                shouldScheduleReconnect: shouldReconnect(after: mappedError)
            )
        }
    }

    private func cancelReconnectTask() {
        reconnectTask?.cancel()
        reconnectTask = nil
    }

    private func mapRealtimeError(_ error: Error) -> APIError {
        if let apiError = error as? APIError {
            return apiError
        }

        return errorMapper.mapTransportError(error)
    }

    private func makeProtocolChannelName(from appChannelName: String) -> String {
        if appChannelName.hasPrefix("private-") {
            return appChannelName
        }

        return "private-\(appChannelName)"
    }

    private func makeEventObject(from text: String) throws -> [String: Any] {
        guard
            let data = text.data(using: .utf8),
            let object = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            throw APIError.transportError("Invalid Reverb event format")
        }

        return object
    }

    private func makeEventName(from object: [String: Any]) throws -> String {
        guard let eventName = object["event"] as? String, !eventName.isEmpty else {
            throw APIError.transportError("Unable to read Reverb event name")
        }

        return eventName
    }

    private func makePayloadString(from rawValue: Any?) -> String {
        if let stringValue = rawValue as? String {
            return stringValue
        }

        guard let rawValue else {
            return ""
        }

        guard JSONSerialization.isValidJSONObject(rawValue) else {
            return ""
        }

        guard let data = try? JSONSerialization.data(withJSONObject: rawValue) else {
            return ""
        }

        return String(decoding: data, as: UTF8.self)
    }

    private func extractPusherErrorMessage(from rawData: Any?) -> String {
        let payloadString = makePayloadString(from: rawData)

        guard let data = payloadString.data(using: .utf8) else {
            return "Realtime connection error"
        }

        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return "Realtime connection error"
        }

        if let message = object["message"] as? String, !message.isEmpty {
            return message
        }

        if let error = object["error"] as? String, !error.isEmpty {
            return error
        }

        return "Realtime connection error"
    }
}

private struct ReverbSubscription {
    let onEvent: AppRealtimeEventHandler
}

private struct ReverbAuthorizationRequest: Encodable {
    let socketId: String
    let channelName: String

    enum CodingKeys: String, CodingKey {
        case socketId = "socket_id"
        case channelName = "channel_name"
    }
}

private struct ReverbAuthorizationResponse: Decodable {
    let auth: String
    let channelData: String?

    enum CodingKeys: String, CodingKey {
        case auth
        case channelData = "channel_data"
    }
}

private struct ReverbOutgoingMessage<Payload: Encodable>: Encodable {
    let event: String
    let data: Payload
}

private struct ReverbSubscribePayload: Encodable {
    let auth: String
    let channel: String
    let channelData: String?

    enum CodingKeys: String, CodingKey {
        case auth
        case channel
        case channelData = "channel_data"
    }
}

private struct EmptyRealtimePayload: Encodable {
}
