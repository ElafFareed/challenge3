import Testing
@testable import Revisit

@MainActor
struct MessageAnalysisViewModelTests {

    @Test func emptyMessageIsNotAnalyzed() async {
        let viewModel = MessageAnalysisViewModel()
        viewModel.message = "   "

        await viewModel.analyze()

        #expect(viewModel.reading == nil)
    }

    @Test func analyzeThenSuggestReply() async {
        let service = MockMessageService(reading: "قراءة", reply: "رد")
        let viewModel = MessageAnalysisViewModel(service: service)
        viewModel.message = "ليش ما رديتي؟"

        await viewModel.analyze()
        #expect(viewModel.reading == "قراءة")
        #expect(viewModel.suggestedReply == nil)

        await viewModel.suggestReply()
        #expect(viewModel.suggestedReply == "رد")
        #expect(viewModel.isLoading == false)
    }

    @Test func resetClearsMessage() async {
        let viewModel = MessageAnalysisViewModel()
        viewModel.message = "رسالة"
        await viewModel.analyze()

        viewModel.reset()

        #expect(viewModel.message.isEmpty)
        #expect(viewModel.reading == nil)
    }
}
