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

    // يقرأ المحادثة ويرجّع كل القراءات المحتملة
    func analyze(_ messages: [ChatMessage]) async throws -> [String] {
        guard let message = messages.lastReceived else { return [] }

        let request = AIMessageRequest(message: message, conversation: messages.forAI())
        let response = try await service.analyzeMessage(from: request)

        let readings = response.readings.map { $0.text }.filter { !$0.isEmpty }
        if !readings.isEmpty {
            // إذا المستخدم ضغط «إلغاء» ما نحفظ
            if !Task.isCancelled { saveToHistory(messages.historyText(), readings: readings) }
            return readings
        }

        // لا توجد قراءات: نعرض ملاحظة الخدمة إن وُجدت
        return response.userNotice.isEmpty ? [] : [response.userNotice]
    }

    // يقترح ردًا بالنبرة المختارة
    func suggestReply(to messages: [ChatMessage], tone: ReplyTone) async throws -> String {
        // الرد بلغة الرسالة نفسها، حتى لو التطبيق بلغة ثانية، لأنه بينرسل لصاحبها
        let language = AppLanguage.of(messages.lastReceived ?? "")
        let request = AISuggestedResponseRequest(
            originalMessage: messages.lastReceived,
            conversation: messages.forAI(in: language),
            userIntention: language == .arabic ? "أريد الرد على هذه الرسالة" : "I want to reply to this message",
            preferredTone: tone.nameForAI(in: language),
            language: language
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
    func nameForAI(in language: AppLanguage) -> String {
        // أسماء الحالات نفسها إنجليزية: polite, firm, ...
        guard language == .arabic else { return "\(self)" }

        return switch self {
        case .polite: "مهذب"
        case .professional: "احترافي"
        case .friendly: "ودّي"
        case .direct: "مباشر"
        case .firm: "حازم"
        case .angry: "غاضب"
        }
    }
}
