import XCTest
@testable import TechSupportApple

final class TechSupportAppleTests: XCTestCase {
    func test_app_environment_builds_app_endpoint_with_custom_values() {
        let appEnvironment = AppEnvironment(
            apiScheme: "http",
            apiHost: "localhost",
            apiPort: nil,
            apiBasePath: "/api/app",
            publicApiBasePath: "/api/public",
            broadcastingAuthPath: "/api/broadcasting/auth",
            reverbScheme: "ws",
            reverbHost: "localhost",
            reverbPort: 8080,
            reverbAppKey: "test-key",
            keychainService: "test.service",
            defaultDeviceName: "Test Device",
            isDebugLoggingEnabled: true,
            allowsInsecureLocalhostTrust: true
        )

        let endpointURL = appEnvironment.endpointURL("auth/login")

        XCTAssertEqual(endpointURL.absoluteString, "http://localhost/api/app/auth/login")
        XCTAssertTrue(appEnvironment.isDebugLoggingEnabled)
        XCTAssertTrue(appEnvironment.allowsInsecureLocalhostTrust)
    }

    func test_api_error_mapper_maps_timeout() {
        let mapper = APIErrorMapper()
        let error = mapper.mapTransportError(URLError(.timedOut))

        XCTAssertEqual(error, .timeout)
    }

    func test_api_error_mapper_maps_offline() {
        let mapper = APIErrorMapper()
        let error = mapper.mapTransportError(URLError(.notConnectedToInternet))

        XCTAssertEqual(error, .offline)
    }

    func test_api_error_mapper_maps_unauthorized_response() {
        let mapper = APIErrorMapper()
        let data = #"{"message":"Unauthenticated"}"#.data(using: .utf8) ?? Data()

        let error = mapper.mapResponseError(statusCode: 401, data: data)

        XCTAssertEqual(error, .unauthorized("Unauthenticated"))
    }

    func test_api_error_mapper_extracts_nested_validation_messages() {
        let mapper = APIErrorMapper()
        let data = """
        {
          "errors": {
            "email": ["Email is required"],
            "password": ["Password is too short"]
          }
        }
        """.data(using: .utf8) ?? Data()

        let message = mapper.extractServerMessage(from: data)

        XCTAssertTrue(message.contains("Email is required"))
        XCTAssertTrue(message.contains("Password is too short"))
    }
}
