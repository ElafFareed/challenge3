import Foundation

protocol LLMServiceProtocol {
    func generateReflection(from request: AIReflectionRequest) async throws -> AIReflectionResponse
}
