import Foundation
import SwiftData

@MainActor
final class ReflectionRepository: ReflectionRepositoryProtocol {
    private let context: ModelContext

    init(controller: PersistenceController) {
        context = controller.container.mainContext
    }

    func save(id: UUID, kind: SessionKind, text: String, context details: String, readings: [String]) throws {
        if let session = try find(id) {
            session.kind = kind
            session.text = text
            session.context = details
            session.readings = readings
            session.date = .now
        } else {
            context.insert(ReflectionSession(
                id: id, kind: kind, text: text, context: details, readings: readings, date: .now
            ))
        }
        try context.save()
    }

    func fetchAll() throws -> [ReflectionSession] {
        try context.fetch(FetchDescriptor(sortBy: [SortDescriptor(\.date, order: .reverse)]))
    }

    func delete(id: UUID) throws {
        guard let session = try find(id) else { return }
        context.delete(session)
        try context.save()
    }

    func deleteAll() throws {
        for session in try fetchAll() { context.delete(session) }
        try context.save()
    }

    private func find(_ id: UUID) throws -> ReflectionSession? {
        try context.fetch(FetchDescriptor(predicate: #Predicate { $0.id == id })).first
    }
}
