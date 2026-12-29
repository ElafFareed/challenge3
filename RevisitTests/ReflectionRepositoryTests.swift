import Foundation
import Testing
@testable import Revisit

// كل اختبار له تخزين مؤقت لحاله، فما يلمس بيانات التطبيق
@MainActor
struct ReflectionRepositoryTests {
    private let controller = PersistenceController(inMemory: true)
    private var repository: ReflectionRepository { ReflectionRepository(controller: controller) }

    private func add(_ kind: SessionKind, _ text: String) throws -> UUID {
        let id = UUID()
        try repository.save(id: id, kind: kind, text: text, context: "", readings: ["قراءة"])
        return id
    }

    @Test func savesAndFetchesNewestFirst() throws {
        _ = try add(.situation, "الأول")
        _ = try add(.message, "الثاني")

        let sessions = try repository.fetchAll()

        #expect(sessions.map(\.text) == ["الثاني", "الأول"])
        #expect(sessions.first?.kind == .message)
        #expect(sessions.first?.readings == ["قراءة"])
    }

    @Test func sameIDUpdatesInsteadOfDuplicating() throws {
        let id = try add(.draft, "مسودة")
        try repository.save(id: id, kind: .writing, text: "كاملة", context: "", readings: ["١", "٢"])

        let sessions = try repository.fetchAll()

        #expect(sessions.count == 1)
        #expect(sessions.first?.kind == .writing)
        #expect(sessions.first?.readings.count == 2)
    }

    @Test func deletesOneThenAll() throws {
        let id = try add(.message, "رسالة")
        _ = try add(.writing, "كتابة")
        _ = try add(.situation, "موقف")

        try repository.delete(id: id)
        #expect(try repository.fetchAll().count == 2)

        try repository.deleteAll()
        #expect(try repository.fetchAll().isEmpty)
    }

    @Test func historyFiltersSearchesAndDeletes() throws {
        let id = try add(.message, "رسالة سارة")
        _ = try add(.situation, "تغيّرت الخطة")
        let history = HistoryViewModel(repository: repository)
        history.load()
        #expect(history.visibleSessions.count == 2)

        history.filter = .message
        #expect(history.visibleSessions.map(\.text) == ["رسالة سارة"])

        history.filter = nil
        history.searchText = "الخطة"
        #expect(history.visibleSessions.map(\.text) == ["تغيّرت الخطة"])

        history.delete(id: id)
        #expect(history.sessions.count == 1)
        try history.deleteAll()
        #expect(history.sessions.isEmpty)
    }

    @Test func dateTextIsReadable() throws {
        let calendar = Calendar(identifier: .gregorian)
        let now = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 26, hour: 12)))
        func text(daysAgo: Int) throws -> String {
            let date = try #require(calendar.date(byAdding: .day, value: -daysAgo, to: now))
            return HistoryViewModel.dateText(date, now: now, language: .arabic)
        }

        #expect(try text(daysAgo: 0) == "اليوم")
        #expect(try text(daysAgo: 1) == "أمس")
        #expect(try text(daysAgo: 3) == "الأربعاء")
        #expect(try text(daysAgo: 20).contains("ديسمبر"))
    }

    // MARK: - الحفظ من الشاشات

    @Test func reflectionIsSavedOnce() async throws {
        let viewModel = ReflectionViewModel(service: MockLLMService(delay: .zero), repository: repository)
        viewModel.selectArea("العمل")
        viewModel.situation = viewModel.options.situations[0].name
        viewModel.feelings = ["محرج"]

        await viewModel.generateReflection()
        await viewModel.showAnotherReading()

        let sessions = try repository.fetchAll()
        #expect(sessions.count == 1)
        #expect(sessions.first?.kind == .situation)
        #expect(sessions.first?.context.contains(AppLanguage.current.text("العمل")) == true)
        #expect(sessions.first?.readings == viewModel.readings)
    }

    @Test func messageIsSavedOnce() async throws {
        let viewModel = MessageAnalysisViewModel(service: MockLLMService(delay: .zero), repository: repository)

        _ = try await viewModel.analyze([ChatMessage(isMine: false, text: "نحتاج نتكلم")])
        _ = try await viewModel.analyze([ChatMessage(isMine: false, text: "نحتاج نتكلم")])
        #expect(try repository.fetchAll().count == 1)

        _ = try await viewModel.analyze([ChatMessage(isMine: false, text: "رسالة ثانية")])
        #expect(try repository.fetchAll().count == 2)
    }

    @Test func draftBecomesWritingAfterAnalysis() async throws {
        let first = FreeWritingViewModel(service: MockLLMService(delay: .zero), repository: repository)
        first.text = "صار موقف"
        first.saveDraft()
        let draft = try #require(try repository.fetchAll().first)
        #expect(draft.kind == .draft)

        // المستخدم يرجع لها لاحقًا من السجل
        let second = FreeWritingViewModel(service: MockLLMService(delay: .zero), repository: repository)
        second.open(draft)
        #expect(second.text == "صار موقف")
        await second.analyze()

        let sessions = try repository.fetchAll()
        #expect(sessions.count == 1)
        #expect(sessions.first?.kind == .writing)
        #expect(sessions.first?.readings == second.readings)
        #expect(sessions.first?.context == "ارتباك")
    }

    @Test func emptyTextIsNotSavedAsDraft() throws {
        let viewModel = FreeWritingViewModel(service: MockLLMService(delay: .zero), repository: repository)
        viewModel.saveDraft()
        #expect(try repository.fetchAll().isEmpty)
    }
}
