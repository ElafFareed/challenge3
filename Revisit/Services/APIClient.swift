import Foundation

// MARK: - API Errors

enum APIClientError: LocalizedError {

    case invalidResponse
    case httpError(statusCode: Int)
    case decodingFailed

    var errorDescription: String? {

        switch self {

        case .invalidResponse:
            return "Invalid server response."

        case .httpError(let statusCode):
            return "Server request failed (HTTP \(statusCode))."

        case .decodingFailed:
            return "Unable to decode the AI response."
        }
    }
}

// MARK: - API Client

struct APIClient {

    private let baseURL: URL
    private let session: URLSession

    init(
        baseURL: URL = URL(string: "http://127.0.0.1:8000")!,
        session: URLSession = .shared
    ) {
        self.baseURL = baseURL
        self.session = session
    }

    // MARK: - POST Request

    func post<Request: Encodable, Response: Decodable>(
        endpoint: String,
        body: Request,
        as responseType: Response.Type
    ) async throws -> Response {

        let url = baseURL.appendingPathComponent(endpoint)

        var request = URLRequest(url: url)

        request.httpMethod = "POST"

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.setValue(
            "application/json",
            forHTTPHeaderField: "Accept"
        )

        request.timeoutInterval = 90

        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(
            for: request
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIClientError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIClientError.httpError(
                statusCode: httpResponse.statusCode
            )
        }

        do {

            return try JSONDecoder().decode(
                responseType,
                from: data
            )

        } catch {

            throw APIClientError.decodingFailed
        }
    }
}
