import Foundation

enum PhoneNumberFormatter {
    static func format(_ value: String?) -> String {
        guard let value else {
            return "Не указан"
        }

        let digits = extractDigits(from: value)

        guard !digits.isEmpty else {
            return "Не указан"
        }

        let normalizedDigits = normalizedRussianDigits(from: digits)

        guard normalizedDigits.localDigits.count == 10 else {
            return value
        }

        return formatRussianNumber(localDigits: normalizedDigits.localDigits)
    }

    static func displayOrFormatted(_ value: String) -> String {
        let digits = extractDigits(from: value)

        guard !digits.isEmpty else {
            return ""
        }

        let normalizedDigits = normalizedRussianDigits(from: digits)
        return formatRussianNumberPartially(localDigits: normalizedDigits.localDigits)
    }

    static func isComplete(_ value: String) -> Bool {
        let digits = extractDigits(from: value)

        guard !digits.isEmpty else {
            return false
        }

        let normalizedDigits = normalizedRussianDigits(from: digits)
        return normalizedDigits.localDigits.count == 10
    }

    static func apiFormatted(_ value: String) -> String? {
        let digits = extractDigits(from: value)

        guard !digits.isEmpty else {
            return nil
        }

        let normalizedDigits = normalizedRussianDigits(from: digits)

        guard normalizedDigits.localDigits.count == 10 else {
            return nil
        }

        return normalizedDigits.countryCode + normalizedDigits.localDigits
    }

    private static func extractDigits(from value: String) -> String {
        String(value.filter(\.isNumber))
    }

    private static func normalizedRussianDigits(from digits: String) -> (countryCode: String, localDigits: String) {
        let cappedDigits = String(digits.prefix(11))

        if let firstDigit = cappedDigits.first, firstDigit == "7" || firstDigit == "8" {
            return ("+7", String(cappedDigits.dropFirst().prefix(10)))
        }

        return ("+7", String(cappedDigits.prefix(10)))
    }

    private static func formatRussianNumber(localDigits: String) -> String {
        let characters = Array(localDigits)

        let areaCode = String(characters[0...2])
        let firstPart = String(characters[3...5])
        let secondPart = String(characters[6...7])
        let thirdPart = String(characters[8...9])

        return "+7 (\(areaCode)) \(firstPart)-\(secondPart)-\(thirdPart)"
    }

    private static func formatRussianNumberPartially(localDigits: String) -> String {
        guard !localDigits.isEmpty else {
            return ""
        }

        let characters = Array(localDigits)
        var result = "+7"

        let areaCodeCount = min(3, characters.count)
        result += " (" + String(characters.prefix(areaCodeCount))

        if characters.count >= 4 {
            result += ")"
        }

        if characters.count > 3 {
            let firstPartEnd = min(6, characters.count)
            result += " " + String(characters[3..<firstPartEnd])
        }

        if characters.count > 6 {
            let secondPartEnd = min(8, characters.count)
            result += "-" + String(characters[6..<secondPartEnd])
        }

        if characters.count > 8 {
            let thirdPartEnd = min(10, characters.count)
            result += "-" + String(characters[8..<thirdPartEnd])
        }

        return result
    }
}
