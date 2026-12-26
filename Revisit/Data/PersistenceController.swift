import SwiftData

/// يفتح مكان الحفظ على الجهاز. البيانات ما تطلع من الجهاز.
@MainActor
final class PersistenceController {
    static let shared = PersistenceController()

    let container: ModelContainer

    /// inMemory: حفظ مؤقت للاختبارات والمعاينات، ينمسح لحاله.
    init(inMemory: Bool = false) {
        do {
            container = try Self.makeContainer(inMemory: inMemory)
        } catch {
            // ما قدرنا نفتح الملف: نكمل بحفظ مؤقت بدل ما يقفل التطبيق
            assertionFailure("تعذّر فتح التخزين: \(error)")
            container = try! Self.makeContainer(inMemory: true)
        }
    }

    private static func makeContainer(inMemory: Bool) throws -> ModelContainer {
        try ModelContainer(
            for: ReflectionSession.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: inMemory)
        )
    }
}
