import Foundation

enum AppConfigurationValueResolver {
    static func makeBuildSettings(
        bundle: Bundle = .main,
        processInfo: ProcessInfo = .processInfo
    ) -> AppBuildSettings {
        let bundleDictionary = bundle.infoDictionary ?? [:]
        let environment = processInfo.environment

        let apiScheme = stringValue(
            key: "API_SCHEME",
            bundleDictionary: bundleDictionary,
            environment: environment,
            defaultValue: "https"
        )

        let apiHost = stringValue(
            key: "API_HOST",
            bundleDictionary: bundleDictionary,
            environment: environment,
            defaultValue: "127.0.0.1"
        )

        let apiPort = intValue(
            key: "API_PORT",
            bundleDictionary: bundleDictionary,
            environment: environment
        )

        let reverbScheme = stringValue(
            key: "REVERB_SCHEME",
            bundleDictionary: bundleDictionary,
            environment: environment,
            defaultValue: apiScheme
        )

        let reverbHost = stringValue(
            key: "REVERB_HOST",
            bundleDictionary: bundleDictionary,
            environment: environment,
            defaultValue: apiHost
        )

        let reverbPort = intValue(
            key: "REVERB_PORT",
            bundleDictionary: bundleDictionary,
            environment: environment
        )

        let reverbAppKey = stringValue(
            key: "REVERB_APP_KEY",
            bundleDictionary: bundleDictionary,
            environment: environment,
            defaultValue: ""
        )

        let keychainService = stringValue(
            key: "KEYCHAIN_SERVICE",
            bundleDictionary: bundleDictionary,
            environment: environment,
            defaultValue: "com.nightlyzzz.TechSupportApple.auth"
        )

        let defaultDeviceName = stringValue(
            key: "DEFAULT_DEVICE_NAME",
            bundleDictionary: bundleDictionary,
            environment: environment,
            defaultValue: DeviceNameProvider.defaultDeviceName
        )

        let isDebugLoggingEnabled = boolValue(
            key: "IS_DEBUG_LOGGING_ENABLED",
            bundleDictionary: bundleDictionary,
            environment: environment,
            defaultValue: false
        )

        let allowsInsecureLocalhostTrust = boolValue(
            key: "ALLOW_INSECURE_LOCALHOST_TRUST",
            bundleDictionary: bundleDictionary,
            environment: environment,
            defaultValue: false
        )

        return AppBuildSettings(
            apiScheme: apiScheme,
            apiHost: apiHost,
            apiPort: apiPort,
            apiBasePath: "/api/app",
            publicApiBasePath: "/api/public",
            broadcastingAuthPath: "/api/broadcasting/auth",
            reverbScheme: reverbScheme,
            reverbHost: reverbHost,
            reverbPort: reverbPort,
            reverbAppKey: reverbAppKey,
            keychainService: keychainService,
            defaultDeviceName: defaultDeviceName,
            isDebugLoggingEnabled: isDebugLoggingEnabled,
            allowsInsecureLocalhostTrust: allowsInsecureLocalhostTrust
        )
    }

    private static func stringValue(
        key: String,
        bundleDictionary: [String: Any],
        environment: [String: String],
        defaultValue: String
    ) -> String {
        if let bundleValue = bundleDictionary[key] as? String {
            let trimmedBundleValue = trimmed(bundleValue)

            if !trimmedBundleValue.isEmpty {
                return trimmedBundleValue
            }
        }

        #if DEBUG
        if let environmentValue = environment[key] {
            let trimmedEnvironmentValue = trimmed(environmentValue)

            if !trimmedEnvironmentValue.isEmpty {
                return trimmedEnvironmentValue
            }
        }
        #endif

        return defaultValue
    }

    private static func intValue(
        key: String,
        bundleDictionary: [String: Any],
        environment: [String: String]
    ) -> Int? {
        if let bundleNumber = bundleDictionary[key] as? NSNumber {
            return bundleNumber.intValue
        }

        if let bundleString = bundleDictionary[key] as? String {
            let trimmedBundleString = trimmed(bundleString)

            if let value = Int(trimmedBundleString) {
                return value
            }
        }

        #if DEBUG
        if let environmentValue = environment[key] {
            let trimmedEnvironmentValue = trimmed(environmentValue)

            if let value = Int(trimmedEnvironmentValue) {
                return value
            }
        }
        #endif

        return nil
    }

    private static func boolValue(
        key: String,
        bundleDictionary: [String: Any],
        environment: [String: String],
        defaultValue: Bool
    ) -> Bool {
        if let bundleBoolean = bundleDictionary[key] as? Bool {
            return bundleBoolean
        }

        if let bundleNumber = bundleDictionary[key] as? NSNumber {
            return bundleNumber.boolValue
        }

        if let bundleString = bundleDictionary[key] as? String,
           let parsedValue = parseBoolean(bundleString) {
            return parsedValue
        }

        #if DEBUG
        if let environmentValue = environment[key],
           let parsedValue = parseBoolean(environmentValue) {
            return parsedValue
        }
        #endif

        return defaultValue
    }

    private static func parseBoolean(_ value: String) -> Bool? {
        switch trimmed(value).lowercased() {
        case "1", "true", "yes":
            return true
        case "0", "false", "no":
            return false
        default:
            return nil
        }
    }

    private static func trimmed(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
