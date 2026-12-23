import Foundation
import Observation

@MainActor
@Observable
final class MessageAnalysisViewModel {
    // الرسالة التي يلصقها المستخدم
    var message = ""

    // النتائج
    var reading: String?
    var suggestedReply: String?

    var isLoading = false
    var errorMessage: String?

    var canAnalyze: Bool {
        !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private let service: MessageServiceProtocol

    init(service: MessageServiceProtocol = MockMessageService()) {
        self.service = service
    }

    func analyze() async {
        guard canAnalyze else { return }

        isLoading = true
        errorMessage = nil
        reading = nil
        suggestedReply = nil

        do {
            reading = try await service.readMessage(message)
        } catch {
            errorMessage = "تعذّرت قراءة الرسالة، حاولي مرة أخرى."
        }

        isLoading = false
    }

    func suggestReply() async {
        guard canAnalyze else { return }

        isLoading = true
        errorMessage = nil

        do {
            suggestedReply = try await service.suggestReply(to: message)
        } catch {
            errorMessage = "تعذّر اقتراح الرد، حاولي مرة أخرى."
        }

        isLoading = false
    }

    func reset() {
        message = ""
        reading = nil
        suggestedReply = nil
        errorMessage = nil
    }
}
