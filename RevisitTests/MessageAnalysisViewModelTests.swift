import Testing
@testable import Revisit

@MainActor
struct MessageAnalysisViewModelTests {

    @Test func emptyMessageIsNotAnalyzed() async throws {
        let viewModel = MessageAnalysisViewModel(service: MockLLMService(delay: .zero))

        let readings = try await viewModel.analyze([ChatMessage(isMine: false, text: "   ")])

        #expect(readings.isEmpty)
    }

    @Test func analyzeReturnsReadings() async throws {
        let viewModel = MessageAnalysisViewModel(service: MockLLMService(delay: .zero))

        let readings = try await viewModel.analyze([ChatMessage(isMine: false, text: "بكرا أبي أكلمك بخصوص شغلك.")])

        #expect(!readings.isEmpty)
    }

    @Test func suggestReplyReturnsText() async throws {
        let viewModel = MessageAnalysisViewModel(service: MockLLMService(delay: .zero))

        let reply = try await viewModel.suggestReply(to: [ChatMessage(isMine: false, text: "بكرا أبي أكلمك.")], tone: .firm)

        #expect(!reply.isEmpty)
    }

    @Test func conversationKeepsOrderAndSpeakers() {
        let messages = [
            ChatMessage(isMine: false, text: "وينك؟"),
            ChatMessage(isMine: true, text: "كنت مشغولة"),
            ChatMessage(isMine: false, text: " تمام "),
            ChatMessage(isMine: true, text: "  ") // فاضية، ما تنحسب
        ]

        #expect(messages.lastReceived == "تمام")
        #expect(messages.forAI(in: .arabic)?.map(\.from) == ["المرسل", "أنت", "المرسل"])
        #expect(messages.historyText(in: .arabic) == "وصلتني: وينك؟\nأنا: كنت مشغولة\nوصلتني: تمام")
    }

    @Test func singleMessageIsNotAConversation() {
        let messages = [ChatMessage(isMine: false, text: "تمام"), ChatMessage(isMine: true)]

        #expect(messages.forAI(in: .arabic) == nil)
        #expect(messages.historyText(in: .arabic) == "تمام")
        // ردّي لحاله ما يكفي، لازم رسالة وصلتني
        #expect([ChatMessage(isMine: true, text: "تمام")].lastReceived == nil)
    }
}
