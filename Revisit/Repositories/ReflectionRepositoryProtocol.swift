import Foundation

/// كل ما نحتاجه من التخزين. الشاشات ما تعرف إن وراه SwiftData.
@MainActor
protocol ReflectionRepositoryProtocol {
    /// يضيف سجلًا جديدًا، أو يحدّث السجل إذا كان له نفس الـ id.
    func save(id: UUID, kind: SessionKind, text: String, context: String, readings: [String]) throws
    /// كل السجلات، الأحدث أول.
    func fetchAll() throws -> [ReflectionSession]
    func delete(id: UUID) throws
    func deleteAll() throws
}
