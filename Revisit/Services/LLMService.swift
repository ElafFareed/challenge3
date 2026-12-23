import Foundation

/// Real AI service that communicates with the Revisit backend.
struct LLMService: RevisitAIServiceProtocol {

    private let apiClient: APIClient

    // MARK: - Initialization

    init(apiClient: APIClient = APIClient()) {
        self.apiClient = apiClient
    }

    // MARK: - Situation Reflection and Regeneration

    func generateReflection(
        from request: AIReflectionRequest
    ) async throws -> AIReflectionResponse {

        try await apiClient.post(
            endpoint: "reflection",
            body: request,
            as: AIReflectionResponse.self
        )
    }

    // MARK: - Message Analysis

    func analyzeMessage(
        from request: AIMessageRequest
    ) async throws -> AIMessageResponse {

        try await apiClient.post(
            endpoint: "message",
            body: request,
            as: AIMessageResponse.self
        )
    }

    // MARK: - Emotion Exploration

    func analyzeEmotions(
        from request: AIEmotionRequest
    ) async throws -> AIEmotionResponse {

        try await apiClient.post(
            endpoint: "emotion",
            body: request,
            as: AIEmotionResponse.self
        )
    }

    // MARK: - Suggested Response Generation

    func generateResponse(
        from request: AISuggestedResponseRequest
    ) async throws -> AISuggestedResponse {

        try await apiClient.post(
            endpoint: "response",
            body: request,
            as: AISuggestedResponse.self
        )
    }
}
