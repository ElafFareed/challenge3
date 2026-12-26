import Foundation

/// On-device AI service powered by Gemma 4 E2B.

@MainActor
struct LLMService: RevisitAIServiceProtocol {

    private let engine = LocalLLMEngine.shared

    // MARK: - Situation Reflection and Regeneration

    func generateReflection(
        from request: AIReflectionRequest
    ) async throws -> AIReflectionResponse {

        let prompt = try PromptBuilder.reflection(
            request
        )

        return try await execute(
            prompt: prompt,
            schema: PromptBuilder.readingsSchema,
            as: AIReflectionResponse.self
        )
    }

    // MARK: - Message Analysis

    func analyzeMessage(
        from request: AIMessageRequest
    ) async throws -> AIMessageResponse {

        let prompt = try PromptBuilder.message(
            request
        )

        return try await execute(
            prompt: prompt,
            schema: PromptBuilder.readingsSchema,
            as: AIMessageResponse.self
        )
    }

    // MARK: - Emotion Exploration

    func analyzeEmotions(
        from request: AIEmotionRequest
    ) async throws -> AIEmotionResponse {

        let prompt = try PromptBuilder.emotion(
            request
        )

        return try await execute(
            prompt: prompt,
            as: AIEmotionResponse.self
        )
    }

    // MARK: - Suggested Response Generation

    func generateResponse(
        from request: AISuggestedResponseRequest
    ) async throws -> AISuggestedResponse {

        let prompt = try PromptBuilder.suggestedResponse(
            request
        )

        return try await execute(
            prompt: prompt,
            as: AISuggestedResponse.self
        )
    }

    // MARK: - Shared Local Inference Pipeline

    private func execute<T: Decodable>(
        prompt: String,
        schema: String = #"{"type": "object"}"#,
        as type: T.Type
    ) async throws -> T {

        // Generate locally.

        let rawResponse = try await engine.generate(
            prompt: prompt,
            schema: schema
        )

        // Validate and decode.

        return try ResponseValidator.decode(
            rawResponse,
            as: type
        )
    }
}
