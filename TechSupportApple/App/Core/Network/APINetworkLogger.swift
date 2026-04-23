import Foundation

final class APINetworkLogger {
    private let isEnabled: Bool

    init(isEnabled: Bool) {
        self.isEnabled = isEnabled
    }

    func logRequest(_ request: URLRequest) {
        guard isEnabled else {
            return
        }

        let method = request.httpMethod ?? "UNKNOWN"
        let url = request.url?.absoluteString ?? "unknown-url"
        let headers = sanitizedHeaders(from: request.allHTTPHeaderFields ?? [:])

        print("API Request \(method) \(url)")
        print("API Request Headers \(headers)")
    }

    func logResponse(
        request: URLRequest,
        data: Data,
        response: HTTPURLResponse
    ) {
        guard isEnabled else {
            return
        }

        let method = request.httpMethod ?? "UNKNOWN"
        let url = request.url?.absoluteString ?? "unknown-url"
        let statusCode = response.statusCode
        let bodyPreview = sanitizedBodyPreview(from: data)

        print("API Response \(method) \(url) status=\(statusCode)")
        if !bodyPreview.isEmpty {
            print("API Response Body \(bodyPreview)")
        }
    }

    func logFailure(
        request: URLRequest,
        error: Error
    ) {
        guard isEnabled else {
            return
        }

        let method = request.httpMethod ?? "UNKNOWN"
        let url = request.url?.absoluteString ?? "unknown-url"

        print("API Failure \(method) \(url) error=\(error.localizedDescription)")
    }

    private func sanitizedHeaders(from headers: [String: String]) -> [String: String] {
        var sanitizedHeaders = headers

        for key in sanitizedHeaders.keys {
            let normalizedKey = key.lowercased()

            if normalizedKey == "authorization" || normalizedKey == "cookie" || normalizedKey == "set-cookie" {
                sanitizedHeaders[key] = "<redacted>"
            }
        }

        return sanitizedHeaders
    }

    private func sanitizedBodyPreview(from data: Data) -> String {
        guard !data.isEmpty else {
            return ""
        }

        guard var text = String(data: data, encoding: .utf8) else {
            return "<non-utf8-body>"
        }

        let sensitivePatterns = [
            "\"access_token\":\"",
            "\"token\":\"",
            "\"password\":\"",
            "\"new_password\":\"",
            "\"authorization\":\""
        ]

        for pattern in sensitivePatterns {
            while let range = text.range(of: pattern) {
                let suffix = text[range.upperBound...]
                guard let closingQuoteIndex = suffix.firstIndex(of: "\"") else {
                    break
                }

                text.replaceSubrange(range.upperBound..<closingQuoteIndex, with: "<redacted>")
            }
        }

        if text.count > 800 {
            return String(text.prefix(800)) + "..."
        }

        return text
    }
}
