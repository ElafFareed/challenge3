import Foundation
import Observation

@MainActor
@Observable
final class ReflectionViewModel {
    // إجابات المستخدم
    var area: String?
    var situation: String?
    // كلام المستخدم في «أكتب إجابة أخرى»
    var otherArea = ""
    var otherSituation = ""
    var people: Set<String> = []
    var details = ""
    var feelings: Set<String> = []

    // حالة شاشة النتيجة
    var isLoading = false
    var readings: [String] = []
    var readingIndex = 0
    var errorMessage: String?

    // القراءة المعروضة الآن
    var reflection: String? {
        readings.indices.contains(readingIndex) ? readings[readingIndex] : nil
    }
    
    private let service: LLMServiceProtocol
    private let repository: ReflectionRepositoryProtocol?
    // رقم السجل: نفس الموقف يتحدّث بدل ما يتكرر
    private var sessionID = UUID()

    init(service: LLMServiceProtocol = MockLLMService(), repository: ReflectionRepositoryProtocol? = nil) {
        self.service = service
        self.repository = repository
    }

    // الإجابة النهائية: اسم الخيار، أو اللي كتبه المستخدم. تكون nil إذا الخانة فاضية
    var areaAnswer: String? {
        area == ReflectionArea.other ? written(otherArea) : area
    }

    var situationAnswer: String? {
        situation == ReflectionArea.otherSituation ? written(otherSituation) : situation
    }

    private func written(_ text: String) -> String? {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }

    // خيارات المجال المختار (أول مجال احتياطًا)
    var options: ReflectionArea {
        ReflectionArea.all.first { $0.name == area } ?? ReflectionArea.all[0]
    }

    // تغيير المجال يمسح الإجابات المرتبطة بالمجال القديم
    func selectArea(_ name: String) {
        guard name != area else { return }
        area = name
        situation = nil
        otherSituation = ""
        people = []
    }

    func togglePerson(_ person: String) {
        if people.contains(person) {
            people.remove(person)
        } else {
            people.insert(person)
        }
    }
    
    func toggleFeeling(_ feeling: String) {
        if feelings.contains(feeling) {
            feelings.remove(feeling)
        } else {
            feelings.insert(feeling)
        }
    }

    // تحليل جديد من البداية
    func generateReflection() async {
        readings = []
        readingIndex = 0
        await loadReadings()
    }

    // يعرض القراءة التالية، وإذا خلصت القراءات يطلب قراءة جديدة
    func showAnotherReading() async {
        if readingIndex + 1 < readings.count {
            readingIndex += 1
        } else {
            await loadReadings()
        }
    }

    private func loadReadings() async {
        isLoading = true
        errorMessage = nil

        let request = AIReflectionRequest(
            whatHappened: situationAnswer ?? "",
            location: areaAnswer,
            people: people.sorted(),
            spokenWords: details.isEmpty ? nil : details,
            emotions: feelings.sorted(),
            rejectedReadings: readings.isEmpty ? nil : readings
        )

        do {
            let response = try await service.generateReflection(from: request)
            // المستخدم طلع من الشاشة، نتجاهل الرد
            if Task.isCancelled { return }
            add(response)
        } catch {
            if Task.isCancelled { return }
            errorMessage = "تعذّر تحليل الموقف. حاول مرة أخرى."
        }

        isLoading = false
    }

    private func add(_ response: AIReflectionResponse) {
        var texts = response.readings.map { $0.text }
        if texts.isEmpty { texts = [response.reflection] }

        let newReadings = texts.filter { !$0.isEmpty && !readings.contains($0) }
        if newReadings.isEmpty {
            // ما فيه جديد: نرجع لأول قراءة
            readingIndex = 0
        } else {
            readingIndex = readings.count
            readings += newReadings
            saveToHistory()
        }
    }

    private func saveToHistory() {
        guard let situationAnswer else { return }
        let details = details.trimmingCharacters(in: .whitespacesAndNewlines)
        let context = [areaAnswer].compactMap { $0 } + people.sorted() + feelings.sorted()
        do {
            try repository?.save(
                id: sessionID,
                kind: .situation,
                text: details.isEmpty ? situationAnswer : situationAnswer + "\n" + details,
                context: context.joined(separator: " · "),
                readings: readings
            )
        } catch {
            // التحليل يبقى ظاهر حتى لو فشل الحفظ
            assertionFailure("تعذّر الحفظ: \(error)")
        }
    }
    
    func reset() {
        sessionID = UUID()
        area = nil
        situation = nil
        otherArea = ""
        otherSituation = ""
        people = []
        details = ""
        feelings = []
        readings = []
        readingIndex = 0
        isLoading = false
        errorMessage = nil
    }
}
