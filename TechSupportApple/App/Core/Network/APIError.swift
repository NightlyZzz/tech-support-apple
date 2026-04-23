import Foundation

enum APIError: Error, LocalizedError, Equatable {
    case invalidResponse
    case invalidStatusCode(Int, String)
    case unauthorized(String?)
    case forbidden(String?)
    case offline
    case timeout
    case cancelled
    case serverUnavailable
    case missingAuthenticationData
    case invalidDepartmentIdentifier
    case invalidConfiguration(String)
    case transportError(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Некорректный ответ сервера"
        case .invalidStatusCode(_, let message):
            return message
        case .unauthorized(let message):
            return normalizedMessage(
                message,
                fallback: "Сессия истекла. Выполните вход заново"
            )
        case .forbidden(let message):
            return normalizedMessage(
                message,
                fallback: "Недостаточно прав для выполнения действия"
            )
        case .offline:
            return "Нет подключения к интернету"
        case .timeout:
            return "Сервер не ответил вовремя. Попробуйте еще раз"
        case .cancelled:
            return "Запрос был отменен"
        case .serverUnavailable:
            return "Сервер временно недоступен"
        case .missingAuthenticationData:
            return "Отсутствуют данные авторизации"
        case .invalidDepartmentIdentifier:
            return "Некорректный идентификатор отдела"
        case .invalidConfiguration(let message):
            return message
        case .transportError(let message):
            return normalizedMessage(
                message,
                fallback: "Не удалось выполнить запрос"
            )
        }
    }

    var isAuthorizationFailure: Bool {
        switch self {
        case .unauthorized, .forbidden:
            return true
        default:
            return false
        }
    }

    private func normalizedMessage(
        _ message: String?,
        fallback: String
    ) -> String {
        guard let message else {
            return fallback
        }

        let trimmedMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmedMessage.isEmpty ? fallback : trimmedMessage
    }
}
