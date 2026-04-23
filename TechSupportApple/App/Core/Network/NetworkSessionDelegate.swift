import Foundation

final class NetworkSessionDelegate: NSObject, URLSessionDelegate {
    private let appEnvironment: AppEnvironment

    init(appEnvironment: AppEnvironment) {
        self.appEnvironment = appEnvironment
    }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge,
        completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
    ) {
        #if DEBUG
        guard appEnvironment.allowsInsecureLocalhostTrust else {
            completionHandler(.performDefaultHandling, nil)
            return
        }

        guard
            challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
            let serverTrust = challenge.protectionSpace.serverTrust
        else {
            completionHandler(.performDefaultHandling, nil)
            return
        }

        let host = challenge.protectionSpace.host.lowercased()
        let isLocalDevelopmentHost = host == "localhost" || host == "127.0.0.1"

        if isLocalDevelopmentHost {
            completionHandler(.useCredential, URLCredential(trust: serverTrust))
            return
        }
        #endif

        completionHandler(.performDefaultHandling, nil)
    }
}
