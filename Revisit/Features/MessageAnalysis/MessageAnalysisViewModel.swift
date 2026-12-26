import Foundation
import Observation

@MainActor
@Observable
final class MessageAnalysisViewModel {

    enum MessageError: Error {
        case emptyReply
    }

    private let service: RevisitAIServiceProtocol
    private let repository: ReflectionRepositoryProtocol?
    // آخر رسالة ورقم سجلها: لو انقرأت مرة ثانية يتحدّث نفس السجل
    private var lastMessage = ""
    private var sessionID = UUID()

    init(service: RevisitAIServiceProtocol = MockLLMService(), repository: ReflectionRepositoryProtocol? = nil) {
        self.service = service
        self.repository = repository
    }

    func reset() {
        lastMessage = ""
        sessionID = UUID()
    }

    private func saveToHistory(_ message: String, readings: [String]) {
        if message != lastMessage {
            lastMessage = message
            sessionID = UUID()
        }
        do {
            try repository?.save(id: sessionID, kind: .message, text: message, context: "", readings: readings)
        } catch {
            assertionFailure("تعذّر الحفظ: \(error)")
        }
    }

    // يقرأ الرسالة ويرجّع كل القراءات المحتملة
    func analyze(_ message: String) async throws -> [String] {
        let text = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return [] }

        let request = AIMessageRequest(message: text)
        let response = try await service.analyzeMessage(from: request)

        let readings = response.readings.map { $0.text }.filter { !$0.isEmpty }
        if !readings.isEmpty {
            // إذا المستخدم ضغط «إلغاء» ما نحفظ
            if !Task.isCancelled { saveToHistory(text, readings: readings) }
            return readings
        }

        // لا توجد قراءات: نعرض ملاحظة الخدمة إن وُجدت
        return response.userNotice.isEmpty ? [] : [response.userNotice]
    }

    // يقترح ردًا بالنبرة المختارة
    func suggestReply(to message: String, tone: ReplyTone) async throws -> String {
        let request = AISuggestedResponseRequest(
            originalMessage: message,
            userIntention: "أريد الرد على هذه الرسالة",
            preferredTone: tone.nameForAI
        )
        let response = try await service.generateResponse(from: request)

        guard !response.suggestedResponse.isEmpty else {
            throw MessageError.emptyReply
        }
        return response.suggestedResponse
    }
}

extension ReplyTone {
    // اسم النبرة كنص نرسله للذكاء الاصطناعي
    var nameForAI: String {
        switch self {
        case .polite: "مهذب"
        case .professional: "احترافي"
        case .friendly: "ودّي"
        case .direct: "مباشر"
        case .firm: "حازم"
        case .angry: "غاضب"
        }
    }
}
