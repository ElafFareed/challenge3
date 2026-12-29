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

        let parts = try await execute(
            prompt: prompt,
            schema: PromptBuilder.reflectionSchema,
            as: AIReflectionParts.self
        )

        return AIReflectionResponse(reflection: parts.text)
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
            schema: PromptBuilder.emotionSchema(request.language),
            as: AIEmotionResponse.self
        )
    }

    // MARK: - Practical Ideas

    func suggestIdeas(
        from request: AIIdeasRequest
    ) async throws -> AIIdeasResponse {

        let prompt = try PromptBuilder.ideas(
            request
        )

        return try await execute(
            prompt: prompt,
            schema: PromptBuilder.ideasSchema,
            as: AIIdeasResponse.self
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
