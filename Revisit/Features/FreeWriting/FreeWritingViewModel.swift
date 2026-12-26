import Foundation
import Observation

@MainActor
@Observable
final class FreeWritingViewModel {
    // ما يكتبه المستخدم
    var text = "" {
        didSet {
            guard text != oldValue else { return }
            previousReadings = []
            // عدّل النص بعد التحليل: نبدأ سجل جديد ونخلي القديم مثل ما هو
            if isAnalyzed {
                isAnalyzed = false
                sessionID = UUID()
            }
        }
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
    private let repository: ReflectionRepositoryProtocol?
    private var sessionID = UUID()
    // هل النص الحالي له تحليل محفوظ؟
    private var isAnalyzed = false
    // آخر نص انحفظ كمسودة، عشان ما نحفظه مرتين
    private var savedDraft = ""

    init(service: LLMServiceProtocol = MockLLMService(), repository: ReflectionRepositoryProtocol? = nil) {
        self.service = service
        self.repository = repository
    }

    // يحفظ الكتابة اللي ما انحللت كمسودة
    func saveDraft() {
        guard canAnalyze, !isAnalyzed, text != savedDraft, !SafetyChecker.needsHelp(text) else { return }
        save(as: .draft)
        savedDraft = text
    }

    // يفتح مسودة من السجل عشان المستخدم يكملها
    func open(_ draft: ReflectionSession) {
        reset()
        text = draft.text
        sessionID = draft.id
        savedDraft = draft.text
    }

    private func save(as kind: SessionKind) {
        do {
            try repository?.save(id: sessionID, kind: kind, text: text, context: "", readings: previousReadings)
        } catch {
            assertionFailure("تعذّر الحفظ: \(error)")
        }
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
            // نفس رقم المسودة، فتتحوّل إلى كتابة مكتملة
            isAnalyzed = true
            save(as: .writing)
        } catch {
            guard !Task.isCancelled, text == currentText else { return }
            errorMessage = "تعذّر تحليل النص. حاول مرة أخرى."
        }

        isLoading = false
    }

    func reset() {
        text = ""
        isAnalyzed = false
        savedDraft = ""
        sessionID = UUID()
        analysis = nil
        isLoading = false
        errorMessage = nil
    }
}
