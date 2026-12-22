import Foundation

/// خدمة وهمية للـ Previews والاختبارات، بلا أي اتصال بالشبكة.
struct MockLLMService: LLMServiceProtocol {
    var response = AIReflectionResponse(reflection: "هذا رد تجريبي من الخدمة الوهمية.")
    var delay: Duration = .milliseconds(300)

    func generateReflection(from request: AIReflectionRequest) async throws -> AIReflectionResponse {
        try await Task.sleep(for: delay)
        return response
    }
}
