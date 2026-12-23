import Foundation
import Observation

@MainActor
@Observable
final class FreeWritingViewModel {
    // ما يكتبه المستخدم
    var text = ""

    // حالة شاشة التحليل
    var isLoading = false
    var analysis: String?
    var errorMessage: String?

    // هل كتب المستخدم شيئًا فعلًا؟
    var canAnalyze: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private let service: LLMServiceProtocol

    init(service: LLMServiceProtocol = MockLLMService()) {
        self.service = service
    }

    func analyze() async {
        guard canAnalyze else { return }

        isLoading = true
        errorMessage = nil

        let request = AIReflectionRequest(whatHappened: text)

        do {
            let response = try await service.generateReflection(from: request)
            analysis = response.reflection
        } catch {
            errorMessage = "تعذّر تحليل النص، حاولي مرة أخرى."
        }

        isLoading = false
    }
    func reset() {
        text = ""
        analysis = nil
        errorMessage = nil
    }
}
