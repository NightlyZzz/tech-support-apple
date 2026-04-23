import XCTest
@testable import TechSupportApple

final class PhoneNumberFormatterTests: XCTestCase {
    func test_format_returns_russian_display_format_for_complete_number() {
        let value = PhoneNumberFormatter.format("+79991234567")

        XCTAssertEqual(value, "+7 (999) 123-45-67")
    }

    func test_display_or_formatted_formats_partial_value() {
        let value = PhoneNumberFormatter.displayOrFormatted("8999123")

        XCTAssertEqual(value, "+7 (999) 123")
    }

    func test_api_formatted_normalizes_number_with_eight_prefix() {
        let value = PhoneNumberFormatter.apiFormatted("8 (999) 123-45-67")

        XCTAssertEqual(value, "+79991234567")
    }

    func test_api_formatted_returns_nil_for_incomplete_number() {
        let value = PhoneNumberFormatter.apiFormatted("99912")

        XCTAssertNil(value)
    }

    func test_is_complete_returns_true_for_full_number() {
        XCTAssertTrue(PhoneNumberFormatter.isComplete("+7 (999) 123-45-67"))
    }
}
