import Foundation
import XCTest
@testable import Revisit

final class APIClientTests: XCTestCase {

    // MARK: - Test Client

    private func makeClient() -> APIClient {

        let configuration = URLSessionConfiguration.ephemeral

        configuration.protocolClasses = [
            MockURLProtocol.self
        ]

        return APIClient(
            baseURL: URL(string: "https://test.revisit.local")!,
            session: URLSession(configuration: configuration)
        )
    }

    // MARK: - Successful Request

    func testSuccessfulResponse() async throws {

        let client = makeClient()

        let result = try await client.post(
            endpoint: "success",
            body: AIReflectionRequest(
                whatHappened: "تغيرت الخطة."
            ),
            as: AIReflectionResponse.self
        )

        XCTAssertEqual(result.status, "ok")
        XCTAssertEqual(result.summary, "Test summary")
    }

    // MARK: - HTTP Error

    func testHTTPError() async {

        let client = makeClient()

        do {

            let _ = try await client.post(
                endpoint: "server-error",
                body: AIReflectionRequest(
                    whatHappened: "Test"
                ),
                as: AIReflectionResponse.self
            )

            XCTFail("Expected HTTP error.")

        } catch APIClientError.httpError(let statusCode) {

            XCTAssertEqual(statusCode, 500)

        } catch {

            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Decoding Error

    func testInvalidJSON() async {

        let client = makeClient()

        do {

            let _ = try await client.post(
                endpoint: "invalid-json",
                body: AIReflectionRequest(
                    whatHappened: "Test"
                ),
                as: AIReflectionResponse.self
            )

            XCTFail("Expected decoding error.")

        } catch APIClientError.decodingFailed {

            // Expected behavior.

        } catch {

            XCTFail("Unexpected error: \(error)")
        }
    }
}

// MARK: - Mock Network

final class MockURLProtocol: URLProtocol {

    override class func canInit(
        with request: URLRequest
    ) -> Bool {

        true
    }

    override class func canonicalRequest(
        for request: URLRequest
    ) -> URLRequest {

        request
    }

    override func startLoading() {

        guard let url = request.url else {
            return
        }

        let statusCode: Int
        let json: String

        switch url.lastPathComponent {

        case "server-error":

            statusCode = 500
            json = """
            {"detail": "Simulated server error"}
            """

        case "invalid-json":

            statusCode = 200
            json = "Invalid JSON"

        default:

            statusCode = 200
            json = """
            {
                "status": "ok",
                "limitations": [],
                "user_notice": "",
                "summary": "Test summary",
                "readings": []
            }
            """
        }

        guard let response = HTTPURLResponse(
            url: url,
            statusCode: statusCode,
            httpVersion: nil,
            headerFields: [
                "Content-Type": "application/json"
            ]
        ) else {
            return
        }

        client?.urlProtocol(
            self,
            didReceive: response,
            cacheStoragePolicy: .notAllowed
        )

        client?.urlProtocol(
            self,
            didLoad: Data(json.utf8)
        )

        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
