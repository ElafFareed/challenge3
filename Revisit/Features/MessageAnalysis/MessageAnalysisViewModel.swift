import Foundation
import Observation

@MainActor
@Observable
final class MessageAnalysisViewModel {

    enum MessageError: Error {
        case emptyReply
    }

    private let service: RevisitAIServiceProtocol

    init(service: RevisitAIServiceProtocol = MockLLMService()) {
        self.service = service
    }

    // يقرأ الرسالة ويرجّع كل القراءات المحتملة
    func analyze(_ message: String) async throws -> [String] {
        let text = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return [] }

        let request = AIMessageRequest(message: text)
        let response = try await service.analyzeMessage(from: request)

        let readings = response.readings.map { $0.text }.filter { !$0.isEmpty }
        if !readings.isEmpty { return readings }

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
