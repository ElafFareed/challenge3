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

    // الأفكار، تنطلب فقط إذا ضغط المستخدم «اقتراح حلول»
    private(set) var ideas: [String] = []
    private(set) var isLoadingIdeas = false
    private(set) var ideasError: String?

    // الإجابات اللي تحلّلت آخر مرة، عشان نعرف هل المستخدم عدّل شي بعدها
    private var analyzedAnswers: Answers?

    // القراءة المعروضة الآن
    var reflection: String? {
        readings.indices.contains(readingIndex) ? readings[readingIndex] : nil
    }
    
    private let service: RevisitAIServiceProtocol
    private let repository: ReflectionRepositoryProtocol?
    // رقم السجل: نفس الموقف يتحدّث بدل ما يتكرر
    private var sessionID = UUID()

    init(service: RevisitAIServiceProtocol = MockLLMService(), repository: ReflectionRepositoryProtocol? = nil) {
        self.service = service
        self.repository = repository
    }

    // الإجابة النهائية: اسم الخيار، أو اللي كتبه المستخدم. تكون nil إذا الخانة فاضية
    var areaAnswer: String? {
        area == ReflectionArea.other ? written(otherArea) : area.map(translated)
    }

    var situationAnswer: String? {
        situation == ReflectionArea.otherSituation ? written(otherSituation) : situation.map(translated)
    }

    // المجال والموقف في سطر واحد: «العمل · تغيّرت الخطة فجأة»
    var choices: String {
        [areaAnswer, situationAnswer].compactMap { $0 }.joined(separator: " · ")
    }

    // أسماء الخيارات محفوظة بالعربي، ونترجمها وقت العرض والحفظ والإرسال للـ AI
    private func translated(_ name: String) -> String {
        AppLanguage.current.text(name)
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
        let unknown = AIReflectionRequest.unknownFeeling
        if feelings.contains(feeling) {
            feelings.remove(feeling)
        } else if feeling == unknown {
            // «لا أعرف» لحالها، ما تجي مع شعور ثاني
            feelings = [unknown]
        } else {
            feelings.remove(unknown)
            feelings.insert(feeling)
        }
    }

    // كل إجابات المستخدم مع بعض
    private struct Answers: Equatable {
        var area, situation: String?
        var otherArea, otherSituation, details: String
        var people, feelings: Set<String>
    }

    private var answers: Answers {
        Answers(
            area: area, situation: situation,
            otherArea: otherArea, otherSituation: otherSituation, details: details,
            people: people, feelings: feelings
        )
    }

    // رجع من صفحة التعديل بدون حفظ: ترجع الإجابات مثل ما كانت
    func cancelEditing() {
        guard let old = analyzedAnswers else { return }
        area = old.area
        situation = old.situation
        otherArea = old.otherArea
        otherSituation = old.otherSituation
        details = old.details
        people = old.people
        feelings = old.feelings
    }

    // صفحة النتيجة ظهرت: نحلّل فقط إذا ما فيه قراءة، أو الإجابات تغيّرت
    func generateReflectionIfNeeded() async {
        if readings.isEmpty || answers != analyzedAnswers {
            await generateReflection()
        } else {
            isLoading = false // لو طلع وقت «تحليل آخر»، ترجع القراءة القديمة
        }
    }

    // تحليل جديد من البداية
    func generateReflection() async {
        analyzedAnswers = answers
        readings = []
        readingIndex = 0
        clearIdeas() // الأفكار القديمة كانت لإجابات ثانية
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
            people: people.sorted().map(translated),
            spokenWords: details.isEmpty ? nil : details,
            // «لا أعرف» تبقى مثل ما هي، لأن PromptBuilder يتعرف عليها
            emotions: feelings.sorted().map { $0 == AIReflectionRequest.unknownFeeling ? $0 : translated($0) },
            rejectedReadings: readings.isEmpty ? nil : readings
        )

        do {
            let response = try await service.generateReflection(from: request)
            // المستخدم طلع من الشاشة، نتجاهل الرد
            if Task.isCancelled { return }
            add(response)
        } catch {
            if Task.isCancelled { return }
            errorMessage = translated("تعذّر تحليل الموقف. حاول مرة أخرى.")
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

    // MARK: - الأفكار

    func loadIdeas() async {
        guard let reflection, ideas.isEmpty, !isLoadingIdeas else { return }

        isLoadingIdeas = true
        ideasError = nil
        let currentAnswers = analyzedAnswers
        let currentSession = sessionID
        // المستخدم عدّل إجاباته أو بدأ موقف جديد، نتجاهل الرد
        var isOutdated: Bool { analyzedAnswers != currentAnswers || sessionID != currentSession }

        do {
            let response = try await service.suggestIdeas(from: AIIdeasRequest(freeText: situationText, reading: reflection))
            guard !isOutdated else { return }
            ideas = response.ideas
        } catch {
            guard !isOutdated else { return }
            ideasError = translated("تعذّر اقتراح الحلول. حاول مرة أخرى.")
        }

        isLoadingIdeas = false
    }

    // إجابات المستخدم كنص واحد، مثل لو كتب الموقف بنفسه
    private var situationText: String {
        let known = feelings.subtracting([AIReflectionRequest.unknownFeeling]).sorted()
        let words = details.trimmingCharacters(in: .whitespacesAndNewlines)
        return [
            "\(translated("المكان")): \(areaAnswer ?? "")",
            "\(translated("ما حدث")): \(situationAnswer ?? "")",
            people.isEmpty ? nil : "\(translated("الموجودون")): \(list(people.sorted()))",
            words.isEmpty ? nil : "\(translated("ما قيل")): «\(words)»",
            known.isEmpty ? nil : "\(translated("شعوري")): \(list(known))"
        ].compactMap { $0 }.joined(separator: "\n")
    }

    private func list(_ names: [String]) -> String {
        AppLanguage.current.list(names.map(translated))
    }

    private func clearIdeas() {
        ideas = []
        isLoadingIdeas = false
        ideasError = nil
    }

    private func saveToHistory() {
        guard let situationAnswer else { return }
        let details = details.trimmingCharacters(in: .whitespacesAndNewlines)
        let context = [areaAnswer].compactMap { $0 } + (people.sorted() + feelings.sorted()).map(translated)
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
        analyzedAnswers = nil
        clearIdeas()
        isLoading = false
        errorMessage = nil
    }
}
