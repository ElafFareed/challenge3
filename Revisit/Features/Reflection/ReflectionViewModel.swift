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
    var reflection: String?
    var errorMessage: String?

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

    func generateReflection() async {
        isLoading = true
        errorMessage = nil

        let story = [area, situation, details]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: " - ")

        let request = AIReflectionRequest(
            whatHappened: story,
            people: people.sorted(),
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
        people = []
        details = ""
        feelings = []
        reflection = nil
        errorMessage = nil
    }
}
