import Foundation

struct APIErrorMapper {
    func mapTransportError(_ error: Error) -> APIError {
        if error is CancellationError {
            return .cancelled
        }

        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .dnsLookupFailed, .cannotFindHost, .cannotConnectToHost:
                return .offline
            case .timedOut:
                return .timeout
            case .cancelled:
                return .cancelled
            case .badServerResponse, .resourceUnavailable:
                return .serverUnavailable
            default:
                return .transportError(urlError.localizedDescription)
            }
        }

        return .transportError(error.localizedDescription)
    }

    func mapResponseError(
        statusCode: Int,
        data: Data
    ) -> APIError {
        let serverMessage = extractServerMessage(from: data)

        switch statusCode {
        case 401:
            return .unauthorized(serverMessage)
        case 403:
            return .forbidden(serverMessage)
        case 503:
            return .serverUnavailable
        default:
            return .invalidStatusCode(statusCode, serverMessage)
        }
    }

    func extractServerMessage(from data: Data) -> String {
        guard !data.isEmpty else {
            return "Не удалось выполнить запрос"
        }

        guard let jsonObject = try? JSONSerialization.jsonObject(with: data) else {
            return "Не удалось выполнить запрос"
        }

        if let dictionary = jsonObject as? [String: Any] {
            if let message = nonEmptyString(for: "message", in: dictionary) {
                return message
            }

            if let error = nonEmptyString(for: "error", in: dictionary) {
                return error
            }

            if let dataDictionary = dictionary["data"] as? [String: Any],
               let message = nonEmptyString(for: "message", in: dataDictionary) {
                return message
            }

            if let errorsDictionary = dictionary["errors"] as? [String: Any] {
                let collectedMessages = flattenedMessages(from: errorsDictionary)

                if !collectedMessages.isEmpty {
                    return collectedMessages.joined(separator: "\n")
                }
            }
        }

        if let array = jsonObject as? [Any] {
            let flattenedArrayMessages = array.compactMap { item -> String? in
                if let string = item as? String {
                    let trimmedString = string.trimmingCharacters(in: .whitespacesAndNewlines)
                    return trimmedString.isEmpty ? nil : trimmedString
                }

                return nil
            }

            if !flattenedArrayMessages.isEmpty {
                return flattenedArrayMessages.joined(separator: "\n")
            }
        }

        return "Не удалось выполнить запрос"
    }

    private func nonEmptyString(
        for key: String,
        in dictionary: [String: Any]
    ) -> String? {
        guard let value = dictionary[key] as? String else {
            return nil
        }

        let trimmedValue = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedValue.isEmpty ? nil : trimmedValue
    }

    private func flattenedMessages(from dictionary: [String: Any]) -> [String] {
        dictionary.values.flatMap { value in
            if let string = value as? String {
                let trimmedValue = string.trimmingCharacters(in: .whitespacesAndNewlines)
                return trimmedValue.isEmpty ? [] : [trimmedValue]
            }

            if let array = value as? [String] {
                return array.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
            }

            return []
        }
    }
}
