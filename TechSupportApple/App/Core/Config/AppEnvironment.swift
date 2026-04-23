import Foundation

struct AppEnvironment {
    let apiScheme: String
    let apiHost: String
    let apiPort: Int?
    let apiBasePath: String
    let publicApiBasePath: String
    let broadcastingAuthPath: String
    let reverbScheme: String
    let reverbHost: String
    let reverbPort: Int?
    let reverbAppKey: String
    let keychainService: String
    let defaultDeviceName: String
    let isDebugLoggingEnabled: Bool
    let allowsInsecureLocalhostTrust: Bool

    static let `default` = AppEnvironment(buildSettings: AppConfigurationValueResolver.makeBuildSettings())

    init(
        apiScheme: String,
        apiHost: String,
        apiPort: Int?,
        apiBasePath: String,
        publicApiBasePath: String,
        broadcastingAuthPath: String,
        reverbScheme: String,
        reverbHost: String,
        reverbPort: Int?,
        reverbAppKey: String,
        keychainService: String,
        defaultDeviceName: String,
        isDebugLoggingEnabled: Bool = false,
        allowsInsecureLocalhostTrust: Bool = false
    ) {
        self.apiScheme = apiScheme
        self.apiHost = apiHost
        self.apiPort = apiPort
        self.apiBasePath = apiBasePath
        self.publicApiBasePath = publicApiBasePath
        self.broadcastingAuthPath = broadcastingAuthPath
        self.reverbScheme = reverbScheme
        self.reverbHost = reverbHost
        self.reverbPort = reverbPort
        self.reverbAppKey = reverbAppKey
        self.keychainService = keychainService
        self.defaultDeviceName = defaultDeviceName
        self.isDebugLoggingEnabled = isDebugLoggingEnabled
        self.allowsInsecureLocalhostTrust = allowsInsecureLocalhostTrust
    }

    init(buildSettings: AppBuildSettings) {
        self.init(
            apiScheme: buildSettings.apiScheme,
            apiHost: buildSettings.apiHost,
            apiPort: buildSettings.apiPort,
            apiBasePath: buildSettings.apiBasePath,
            publicApiBasePath: buildSettings.publicApiBasePath,
            broadcastingAuthPath: buildSettings.broadcastingAuthPath,
            reverbScheme: buildSettings.reverbScheme,
            reverbHost: buildSettings.reverbHost,
            reverbPort: buildSettings.reverbPort,
            reverbAppKey: buildSettings.reverbAppKey,
            keychainService: buildSettings.keychainService,
            defaultDeviceName: buildSettings.defaultDeviceName,
            isDebugLoggingEnabled: buildSettings.isDebugLoggingEnabled,
            allowsInsecureLocalhostTrust: buildSettings.allowsInsecureLocalhostTrust
        )
    }

    var apiBaseURL: URL {
        buildURL(
            scheme: apiScheme,
            host: apiHost,
            port: apiPort,
            path: apiBasePath
        )
    }

    var publicApiBaseURL: URL {
        buildURL(
            scheme: apiScheme,
            host: apiHost,
            port: apiPort,
            path: publicApiBasePath
        )
    }

    func endpointURL(_ path: String) -> URL {
        buildAbsoluteEndpointURL(baseURL: apiBaseURL, path: path)
    }

    func publicEndpointURL(_ path: String) -> URL {
        buildAbsoluteEndpointURL(baseURL: publicApiBaseURL, path: path)
    }

    func broadcastingAuthURL() -> URL {
        buildURL(
            scheme: apiScheme,
            host: apiHost,
            port: apiPort,
            path: broadcastingAuthPath
        )
    }

    func reverbWebSocketURL() throws -> URL {
        guard !reverbAppKey.isEmpty else {
            throw APIError.invalidConfiguration("Не указан ключ приложения Reverb")
        }

        let webSocketScheme = reverbScheme == "https" ? "wss" : "ws"
        let baseURL = buildURL(
            scheme: webSocketScheme,
            host: reverbHost,
            port: reverbPort,
            path: "/app/\(reverbAppKey)"
        )

        guard var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false) else {
            throw APIError.invalidConfiguration("Некорректная конфигурация URL Reverb")
        }

        components.queryItems = [
            URLQueryItem(name: "protocol", value: "7"),
            URLQueryItem(name: "client", value: "swift"),
            URLQueryItem(name: "version", value: "1.0")
        ]

        guard let url = components.url else {
            throw APIError.invalidConfiguration("Некорректная конфигурация URL Reverb")
        }

        return url
    }

    private func buildURL(
        scheme: String,
        host: String,
        port: Int?,
        path: String
    ) -> URL {
        var components = URLComponents()
        components.scheme = scheme
        components.host = host
        components.port = port
        components.path = normalizedBasePath(path)

        guard let url = components.url else {
            fatalError("Некорректная конфигурация URL")
        }

        return url
    }

    private func buildAbsoluteEndpointURL(baseURL: URL, path: String) -> URL {
        let normalizedRelativePath = normalizedEndpointPath(path)
        let url = baseURL.appendingPathComponent(normalizedRelativePath)

        return url.absoluteURL
    }

    private func normalizedBasePath(_ path: String) -> String {
        var normalizedPath = path.trimmingCharacters(in: .whitespacesAndNewlines)

        if !normalizedPath.hasPrefix("/") {
            normalizedPath = "/" + normalizedPath
        }

        while normalizedPath.count > 1 && normalizedPath.hasSuffix("/") {
            normalizedPath.removeLast()
        }

        return normalizedPath
    }

    private func normalizedEndpointPath(_ path: String) -> String {
        var normalizedPath = path.trimmingCharacters(in: .whitespacesAndNewlines)

        while normalizedPath.hasPrefix("/") {
            normalizedPath.removeFirst()
        }

        return normalizedPath
    }
}
