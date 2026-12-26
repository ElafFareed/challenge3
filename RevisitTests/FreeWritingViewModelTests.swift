import Testing
@testable import Revisit

@MainActor
struct FreeWritingViewModelTests {

    @Test func emptyTextIsNotAnalyzed() async {
        let viewModel = FreeWritingViewModel()
        viewModel.text = "   \n "

        await viewModel.analyze()

        #expect(viewModel.canAnalyze == false)
        #expect(viewModel.analysis == nil)
    }

    @Test func analyzeSavesResponse() async {
        let service = MockLLMService(
            response: AIReflectionResponse(reflection: "تحليل للاختبار"),
            delay: .zero
        )
        let viewModel = FreeWritingViewModel(service: service)
        viewModel.text = "صار موقف في العمل"

        await viewModel.analyze()

        #expect(viewModel.analysis == "تحليل للاختبار")
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.isLoading == false)
    }

    @Test func analyzingAgainGivesNewReading() async {
        let viewModel = FreeWritingViewModel(service: MockLLMService(delay: .zero))
        viewModel.text = "صار موقف في العمل"

        await viewModel.analyze()
        let first = viewModel.analysis
        await viewModel.analyze()

        #expect(viewModel.analysis != nil)
        #expect(viewModel.analysis != first)
    }

    @Test func resetClearsText() async {
        let viewModel = FreeWritingViewModel()
        viewModel.text = "صار موقف"
        await viewModel.analyze()

        viewModel.reset()

        #expect(viewModel.text.isEmpty)
        #expect(viewModel.analysis == nil)
    }
}
