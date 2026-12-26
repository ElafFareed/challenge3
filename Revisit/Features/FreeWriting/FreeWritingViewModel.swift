import Foundation
import Observation

@MainActor
@Observable
final class FreeWritingViewModel {
    // ما يكتبه المستخدم
    var text = "" {
        didSet { if text != oldValue { previousReadings = [] } }
    }
    // القراءات السابقة لنفس النص، عشان «إعادة التحليل» تعطي قراءة جديدة
    private var previousReadings: [String] = []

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

        let currentText = text
        let request = AIReflectionRequest(
            whatHappened: currentText,
            rejectedReadings: previousReadings.isEmpty ? nil : previousReadings
        )

        do {
            let response = try await service.generateReflection(from: request)
            // المستخدم طلع أو غيّر النص، نتجاهل الرد
            guard !Task.isCancelled, text == currentText else { return }
            analysis = response.reflection
            previousReadings.append(response.reflection)
        } catch {
            guard !Task.isCancelled, text == currentText else { return }
            errorMessage = "تعذّر تحليل النص. حاول مرة أخرى."
        }

        isLoading = false
    }
    func reset() {
        text = ""
        analysis = nil
        isLoading = false
        errorMessage = nil
    }
}
