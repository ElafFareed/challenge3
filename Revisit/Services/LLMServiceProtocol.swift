import Foundation

/// Interface for situation reflection.
protocol LLMServiceProtocol {

    func generateReflection(
        from request: AIReflectionRequest
    ) async throws -> AIReflectionResponse
}

/// Complete interface for Revisit's AI capabilities.
protocol RevisitAIServiceProtocol: LLMServiceProtocol {

    func analyzeMessage(
        from request: AIMessageRequest
    ) async throws -> AIMessageResponse

    func analyzeEmotions(
        from request: AIEmotionRequest
    ) async throws -> AIEmotionResponse

    func generateResponse(
        from request: AISuggestedResponseRequest
    ) async throws -> AISuggestedResponse
}
