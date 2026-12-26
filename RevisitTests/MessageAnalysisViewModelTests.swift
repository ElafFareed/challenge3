import Testing
@testable import Revisit

@MainActor
struct MessageAnalysisViewModelTests {

    @Test func emptyMessageIsNotAnalyzed() async throws {
        let viewModel = MessageAnalysisViewModel(service: MockLLMService(delay: .zero))

        let readings = try await viewModel.analyze("   ")

        #expect(readings.isEmpty)
    }

    @Test func analyzeReturnsReadings() async throws {
        let viewModel = MessageAnalysisViewModel(service: MockLLMService(delay: .zero))

        let readings = try await viewModel.analyze("بكرا أبي أكلمك بخصوص شغلك.")

        #expect(!readings.isEmpty)
    }

    @Test func suggestReplyReturnsText() async throws {
        let viewModel = MessageAnalysisViewModel(service: MockLLMService(delay: .zero))

        let reply = try await viewModel.suggestReply(to: "بكرا أبي أكلمك.", tone: .firm)

        #expect(!reply.isEmpty)
    }
}
