import Foundation
import Observation

@MainActor
@Observable
final class FreeWritingViewModel {
    // ما يكتبه المستخدم
    var text = "" {
        didSet {
            guard text != oldValue else { return }
            // عدّل النص بعد التحليل: نبدأ سجل جديد ونخلي القديم مثل ما هو
            if isAnalyzed { sessionID = UUID() }
            clearAnalysis()
        }
    }

    // نتيجة التحليل
    private(set) var readings: [String] = []
    private(set) var readingIndex = 0
    private(set) var emotions: [String] = []
    private(set) var notice: String?      // ملاحظة الخدمة إذا الكلام ما يكفي للتحليل

    // الأفكار، تنطلب فقط إذا ضغط المستخدم «اقتراح حلول»
    private(set) var ideas: [String] = []

    // حالة الشاشة
    private(set) var isLoading = false
    private(set) var isLoadingIdeas = false
    var errorMessage: String?
    var ideasError: String?

    // القراءة المعروضة
    var reading: String? {
        readings.indices.contains(readingIndex) ? readings[readingIndex] : nil
    }

    // هل كتب المستخدم شيئًا فعلًا؟
    var canAnalyze: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private let service: RevisitAIServiceProtocol
    private let repository: ReflectionRepositoryProtocol?
    private var sessionID = UUID()
    // هل النص الحالي له تحليل محفوظ؟
    private var isAnalyzed: Bool { !readings.isEmpty }
    // آخر نص انحفظ كمسودة، عشان ما نحفظه مرتين
    private var savedDraft = ""

    init(service: RevisitAIServiceProtocol = MockLLMService(), repository: ReflectionRepositoryProtocol? = nil) {
        self.service = service
        self.repository = repository
    }

    // MARK: - التحليل

    func analyze() async {
        // نفس النص له تحليل جاهز، ما نعيده
        guard canAnalyze, !isAnalyzed else { return }

        isLoading = true
        errorMessage = nil
        let currentText = text

        do {
            let response = try await service.analyzeEmotions(from: AIEmotionRequest(freeText: currentText))
            // المستخدم طلع أو غيّر النص، نتجاهل الرد
            guard !Task.isCancelled, text == currentText else { return }
            readings = response.readings.map(\.text).filter { !$0.isEmpty }
            // بدون تكرار، وثلاثة على الأكثر مثل التصميم
            for emotion in response.possibleEmotions.map(\.emotion) where !emotions.contains(emotion) && emotions.count < 3 {
                emotions.append(emotion)
            }
            if isAnalyzed {
                // نفس رقم المسودة، فتتحوّل إلى كتابة مكتملة
                save(as: .writing)
            } else {
                notice = response.userNotice.isEmpty ? AppLanguage.current.text("أضف تفاصيل أكثر حتى نفهم الموقف.") : response.userNotice
            }
        } catch {
            guard !Task.isCancelled, text == currentText else { return }
            errorMessage = AppLanguage.current.text("تعذّر تحليل النص. حاول مرة أخرى.")
        }

        isLoading = false
    }

    // «قراءة أخرى»: ينتقل بين القراءات، وبعد الأخيرة يرجع للأولى
    func showNextReading() {
        guard !readings.isEmpty else { return }
        readingIndex = (readingIndex + 1) % readings.count
    }

    // MARK: - الأفكار

    func loadIdeas() async {
        guard let reading, ideas.isEmpty, !isLoadingIdeas else { return }

        isLoadingIdeas = true
        ideasError = nil
        let currentText = text

        do {
            let response = try await service.suggestIdeas(from: AIIdeasRequest(freeText: currentText, reading: reading))
            guard text == currentText else { return }
            ideas = response.ideas
        } catch {
            guard text == currentText else { return }
            ideasError = AppLanguage.current.text("تعذّر اقتراح الحلول. حاول مرة أخرى.")
        }

        isLoadingIdeas = false
    }

    // MARK: - الحفظ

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
            try repository?.save(
                id: sessionID, kind: kind, text: text, context: emotions.joined(separator: " · "), readings: readings
            )
        } catch {
            assertionFailure("تعذّر الحفظ: \(error)")
        }
    }

    func reset() {
        text = ""
        savedDraft = ""
        sessionID = UUID()
        clearAnalysis()
    }

    private func clearAnalysis() {
        readings = []
        readingIndex = 0
        emotions = []
        notice = nil
        ideas = []
        isLoading = false
        isLoadingIdeas = false
        errorMessage = nil
        ideasError = nil
    }
}
