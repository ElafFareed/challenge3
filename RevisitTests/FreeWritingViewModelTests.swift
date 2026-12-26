import Testing
@testable import Revisit

@MainActor
struct FreeWritingViewModelTests {

    private func makeViewModel(_ text: String = "صار موقف في العمل") -> FreeWritingViewModel {
        let viewModel = FreeWritingViewModel(service: MockLLMService(delay: .zero))
        viewModel.text = text
        return viewModel
    }

    @Test func emptyTextIsNotAnalyzed() async {
        let viewModel = makeViewModel("   \n ")

        await viewModel.analyze()

        #expect(viewModel.canAnalyze == false)
        #expect(viewModel.reading == nil)
    }

    @Test func analyzeGivesReadingsAndEmotions() async {
        let viewModel = makeViewModel()

        await viewModel.analyze()

        #expect(viewModel.readings.count == 2)
        #expect(viewModel.emotions == ["ارتباك"])
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.isLoading == false)
    }

    @Test func nextReadingGoesBackToFirst() async {
        let viewModel = makeViewModel()
        await viewModel.analyze()
        let first = viewModel.reading

        viewModel.showNextReading()
        #expect(viewModel.reading != first)

        viewModel.showNextReading()
        #expect(viewModel.reading == first)
    }

    @Test func ideasLoadAfterAnalysis() async {
        let viewModel = makeViewModel()
        await viewModel.loadIdeas()
        #expect(viewModel.ideas.isEmpty)

        await viewModel.analyze()
        await viewModel.loadIdeas()
        #expect(viewModel.ideas.count == 3)
    }

    @Test func editingTextClearsAnalysis() async {
        let viewModel = makeViewModel()
        await viewModel.analyze()

        viewModel.text += " اليوم"

        #expect(viewModel.reading == nil)
        #expect(viewModel.emotions.isEmpty)
    }

    @Test func resetClearsText() async {
        let viewModel = makeViewModel()
        await viewModel.analyze()

        viewModel.reset()

        #expect(viewModel.text.isEmpty)
        #expect(viewModel.reading == nil)
    }
}
