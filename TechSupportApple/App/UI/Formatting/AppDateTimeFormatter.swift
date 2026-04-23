import Foundation

enum AppDateTimeFormatter {
    static func format(_ value: String) -> String {
        guard let date = isoDate(from: value) else {
            return value
        }

        return combinedFormatter.string(from: date)
    }

    static func date(_ value: String) -> String {
        guard let date = isoDate(from: value) else {
            return value
        }

        return dateFormatter.string(from: date)
    }

    static func time(_ value: String) -> String {
        guard let date = isoDate(from: value) else {
            return value
        }

        return timeFormatter.string(from: date)
    }

    private static func isoDate(from value: String) -> Date? {
        isoFormatterWithFractionalSeconds.date(from: value)
            ?? isoFormatter.date(from: value)
    }

    private static let isoFormatterWithFractionalSeconds: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    private static let combinedFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy HH:mm"
        return formatter
    }()

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter
    }()

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
}
