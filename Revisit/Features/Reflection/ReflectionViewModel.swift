import Foundation
import Observation

@MainActor
@Observable
final class ReflectionViewModel {
    // إجابات المستخدم
    var area: String?
    var situation: String?
    var details = ""
    var feelings: Set<String> = []

    // حالة شاشة النتيجة
    var isLoading = false
    var reflection: String?
    var errorMessage: String?

    private let service: LLMServiceProtocol

    init(service: LLMServiceProtocol = MockLLMService()) {
        self.service = service
    }

    func toggleFeeling(_ feeling: String) {
        if feelings.contains(feeling) {
            feelings.remove(feeling)
        } else {
            feelings.insert(feeling)
        }
    }

    func generateReflection() async {
        isLoading = true
        errorMessage = nil

        let story = [area, situation, details]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: " - ")

        let request = AIReflectionRequest(
            whatHappened: story,
            emotions: feelings.sorted()
        )

        do {
            let response = try await service.generateReflection(from: request)
            reflection = response.reflection
        } catch {
            errorMessage = "تعذّر تحليل الموقف، حاولي مرة أخرى."
        }

        isLoading = false
    }
    func reset() {
        area = nil
        situation = nil
        details = ""
        feelings = []
        reflection = nil
        errorMessage = nil
    }
}
