import Foundation
import Observation

@MainActor
@Observable
final class ReflectionViewModel {
    // إجابات المستخدم
    var area: String?
    var situation: String?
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

    init(service: LLMServiceProtocol = MockLLMService()) {
        self.service = service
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
            whatHappened: situation ?? "",
            location: area,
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
        }
    }
    
    func reset() {
        area = nil
        situation = nil
        people = []
        details = ""
        feelings = []
        readings = []
        readingIndex = 0
        isLoading = false
        errorMessage = nil
    }
}
