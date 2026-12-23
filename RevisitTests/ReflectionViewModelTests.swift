import Testing
@testable import Revisit

@MainActor
struct ReflectionViewModelTests {

    @Test func toggleFeelingAddsThenRemoves() {
        let viewModel = ReflectionViewModel()

        viewModel.toggleFeeling("قلق")
        #expect(viewModel.feelings == ["قلق"])

        viewModel.toggleFeeling("قلق")
        #expect(viewModel.feelings.isEmpty)
    }

    @Test func generateReflectionSavesResponse() async {
        let service = MockLLMService(
            response: AIReflectionResponse(reflection: "رد للاختبار"),
            delay: .zero
        )
        let viewModel = ReflectionViewModel(service: service)
        viewModel.area = "العمل"

        await viewModel.generateReflection()

        #expect(viewModel.reflection == "رد للاختبار")
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.isLoading == false)
    }
    @Test func resetClearsAnswers() async {
        let viewModel = ReflectionViewModel()
        viewModel.area = "العمل"
        viewModel.details = "تفاصيل"
        viewModel.toggleFeeling("قلق")
        await viewModel.generateReflection()

        viewModel.reset()

        #expect(viewModel.area == nil)
        #expect(viewModel.details.isEmpty)
        #expect(viewModel.feelings.isEmpty)
        #expect(viewModel.reflection == nil)
    }
}
