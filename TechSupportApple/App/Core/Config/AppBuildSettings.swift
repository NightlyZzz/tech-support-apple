import Foundation

struct AppBuildSettings {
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
}
