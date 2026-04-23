import Foundation

final class APIClient {
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    private let errorMapper: APIErrorMapper
    private let logger: APINetworkLogger
    private let sessionInvalidationCenter: AppSessionInvalidationCenter

    init(
        session: URLSession? = nil,
        appEnvironment: AppEnvironment = .default,
        logger: APINetworkLogger? = nil,
        sessionInvalidationCenter: AppSessionInvalidationCenter = .shared
    ) {
        if let session {
            self.session = session
        } else {
            let configuration = URLSessionConfiguration.default
            configuration.waitsForConnectivity = false
            configuration.timeoutIntervalForRequest = 15
            configuration.timeoutIntervalForResource = 30

            self.session = URLSession(
                configuration: configuration,
                delegate: NetworkSessionDelegate(appEnvironment: appEnvironment),
                delegateQueue: nil
            )
        }

        let jsonDecoder = JSONDecoder()
        jsonDecoder.keyDecodingStrategy = .convertFromSnakeCase
        self.decoder = jsonDecoder

        let jsonEncoder = JSONEncoder()
        jsonEncoder.keyEncodingStrategy = .convertToSnakeCase
        self.encoder = jsonEncoder

        self.errorMapper = APIErrorMapper()
        self.logger = logger ?? APINetworkLogger(isEnabled: appEnvironment.isDebugLoggingEnabled)
        self.sessionInvalidationCenter = sessionInvalidationCenter
    }

    func get<Response: Decodable>(
        url: URL,
        accessToken: String? = nil,
        responseType: Response.Type
    ) async throws -> Response {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        applyDefaultHeaders(to: &request, accessToken: accessToken)

        return try await execute(request, responseType: responseType)
    }

    func post<RequestBody: Encodable, Response: Decodable>(
        url: URL,
        body: RequestBody,
        accessToken: String? = nil,
        responseType: Response.Type
    ) async throws -> Response {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        applyDefaultHeaders(to: &request, accessToken: accessToken)
        request.httpBody = try encoder.encode(body)

        return try await execute(request, responseType: responseType)
    }

    func put<RequestBody: Encodable, Response: Decodable>(
        url: URL,
        body: RequestBody,
        accessToken: String? = nil,
        responseType: Response.Type
    ) async throws -> Response {
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        applyDefaultHeaders(to: &request, accessToken: accessToken)
        request.httpBody = try encoder.encode(body)

        return try await execute(request, responseType: responseType)
    }

    func delete<Response: Decodable>(
        url: URL,
        accessToken: String? = nil,
        responseType: Response.Type
    ) async throws -> Response {
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        applyDefaultHeaders(to: &request, accessToken: accessToken)

        return try await execute(request, responseType: responseType)
    }

    private func execute<Response: Decodable>(
        _ request: URLRequest,
        responseType: Response.Type
    ) async throws -> Response {
        logger.logRequest(request)

        do {
            let (data, response) = try await session.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }

            logger.logResponse(
                request: request,
                data: data,
                response: httpResponse
            )

            guard (200...299).contains(httpResponse.statusCode) else {
                let mappedError = errorMapper.mapResponseError(
                    statusCode: httpResponse.statusCode,
                    data: data
                )

                handleSessionInvalidationIfNeeded(for: mappedError)
                throw mappedError
            }

            do {
                return try decoder.decode(responseType, from: data)
            } catch {
                throw APIError.transportError("Не удалось обработать ответ сервера")
            }
        } catch let apiError as APIError {
            logger.logFailure(request: request, error: apiError)
            throw apiError
        } catch {
            logger.logFailure(request: request, error: error)

            let mappedError = errorMapper.mapTransportError(error)
            handleSessionInvalidationIfNeeded(for: mappedError)
            throw mappedError
        }
    }

    private func applyDefaultHeaders(
        to request: inout URLRequest,
        accessToken: String?
    ) {
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let accessToken, !accessToken.isEmpty {
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        }
    }

    private func handleSessionInvalidationIfNeeded(for error: APIError) {
        guard error.isAuthorizationFailure else {
            return
        }

        sessionInvalidationCenter.notifySessionExpired(message: error.errorDescription)
    }
}
