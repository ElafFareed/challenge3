import Foundation
import Observation

@MainActor
@Observable
final class HistoryViewModel {
    private(set) var sessions: [ReflectionSession] = []
    var filter: SessionKind?   // nil = الكل
    var searchText = ""
    var hasError = false

    private let repository: ReflectionRepositoryProtocol

    init(repository: ReflectionRepositoryProtocol) {
        self.repository = repository
    }

    // السجلات بعد الفلتر والبحث
    var visibleSessions: [ReflectionSession] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        return sessions.filter { session in
            (filter == nil || session.kind == filter)
                && (query.isEmpty || session.text.localizedStandardContains(query))
        }
    }

    func session(id: UUID) -> ReflectionSession? {
        sessions.first { $0.id == id }
    }

    func load() {
        do {
            sessions = try repository.fetchAll()
            hasError = false
        } catch {
            hasError = true
        }
    }

    func delete(id: UUID) {
        do {
            // نشيله من الشاشة أول، بعدين من التخزين
            sessions.removeAll { $0.id == id }
            try repository.delete(id: id)
            hasError = false
        } catch {
            load()
            hasError = true
        }
    }

    func deleteAll() throws {
        sessions = []
        defer { load() }
        try repository.deleteAll()
    }

    /// اليوم، أمس، اسم اليوم إذا قبل أقل من أسبوع، وإلا التاريخ.
    static func dateText(_ date: Date, now: Date = .now, language: AppLanguage = .current) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = language.locale
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)
        ).day ?? 0

        if days == 0 { return language.text("اليوم") }
        if days == 1 { return language.text("أمس") }

        let formatter = DateFormatter()
        formatter.calendar = calendar
        // أرقام عربية: ٨ ديسمبر
        formatter.locale = language == .arabic ? Locale(identifier: "ar@numbers=arab") : language.locale
        formatter.dateFormat = (2..<7).contains(days) ? "EEEE" : "d MMMM"
        return formatter.string(from: date)
    }
}
