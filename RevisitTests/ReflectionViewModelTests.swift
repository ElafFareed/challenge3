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
    
    @Test func changingAreaClearsOldChoices() {
        let viewModel = ReflectionViewModel()
        viewModel.selectArea("العمل")
        viewModel.situation = "ملاحظة على عملي"
        viewModel.togglePerson("المشرف")

        viewModel.selectArea("العائلة")

        #expect(viewModel.situation == nil)
        #expect(viewModel.people.isEmpty)
        #expect(viewModel.options.people.contains("الأم"))
    }
    
    @Test func showAnotherReadingMovesThenAsksForMore() async {
        let viewModel = ReflectionViewModel(service: MockLLMService(delay: .zero))

        await viewModel.generateReflection()
        #expect(viewModel.readings.count == 2)
        #expect(viewModel.readingIndex == 0)

        // القراءة الثانية موجودة أصلًا
        await viewModel.showAnotherReading()
        #expect(viewModel.readingIndex == 1)

        // خلصت القراءات، فيطلب قراءة جديدة
        await viewModel.showAnotherReading()
        #expect(viewModel.readings.count == 3)
        #expect(viewModel.readingIndex == 2)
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
