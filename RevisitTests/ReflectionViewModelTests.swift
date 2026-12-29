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
    
    @Test func writtenAnswerReplacesOtherOption() {
        let viewModel = ReflectionViewModel()

        // اختيار عادي: الإجابة هي اسم الخيار
        viewModel.selectArea("العمل")
        viewModel.situation = "ملاحظة على عملي"
        #expect(viewModel.areaAnswer == AppLanguage.current.text("العمل"))
        #expect(viewModel.situationAnswer == AppLanguage.current.text("ملاحظة على عملي"))

        // «إجابة أخرى» فاضية: ما نقدر نكمل
        viewModel.selectArea(ReflectionArea.other)
        viewModel.situation = ReflectionArea.otherSituation
        viewModel.otherSituation = "   "
        #expect(viewModel.areaAnswer == nil)
        #expect(viewModel.situationAnswer == nil)

        // بعد الكتابة: الإجابة هي كلام المستخدم
        viewModel.otherArea = "المستشفى"
        viewModel.otherSituation = " تأخر الموعد "
        #expect(viewModel.areaAnswer == "المستشفى")
        #expect(viewModel.situationAnswer == "تأخر الموعد")
        #expect(viewModel.choices == "المستشفى · تأخر الموعد")

        // تغيير المجال يمسح الموقف المكتوب
        viewModel.selectArea("العائلة")
        #expect(viewModel.otherSituation.isEmpty)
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

    @Test func unchangedAnswersAreNotAnalyzedAgain() async {
        let viewModel = ReflectionViewModel(service: MockLLMService(delay: .zero))
        viewModel.selectArea("العمل")
        await viewModel.generateReflectionIfNeeded()
        await viewModel.showAnotherReading()

        // رجع للنتيجة بدون تعديل: تبقى نفس القراءة
        await viewModel.generateReflectionIfNeeded()
        #expect(viewModel.readingIndex == 1)

        // عدّل شعوره: تحليل جديد من أول قراءة
        viewModel.toggleFeeling("متوتر")
        await viewModel.generateReflectionIfNeeded()
        #expect(viewModel.readingIndex == 0)
    }

    @Test func cancelEditingBringsOldAnswersBack() async {
        let viewModel = ReflectionViewModel(service: MockLLMService(delay: .zero))
        viewModel.selectArea("العمل")
        viewModel.situation = "ملاحظة على عملي"
        viewModel.togglePerson("المشرف")
        viewModel.details = "كلام"
        await viewModel.generateReflection()

        viewModel.selectArea("العائلة")
        viewModel.details = "كلام ثاني"
        viewModel.cancelEditing()

        #expect(viewModel.area == "العمل")
        #expect(viewModel.situation == "ملاحظة على عملي")
        #expect(viewModel.people == ["المشرف"])
        #expect(viewModel.details == "كلام")
    }

    @Test func unknownFeelingStaysAlone() {
        let viewModel = ReflectionViewModel()
        viewModel.toggleFeeling("متوتر")

        viewModel.toggleFeeling(AIReflectionRequest.unknownFeeling)
        #expect(viewModel.feelings == [AIReflectionRequest.unknownFeeling])

        viewModel.toggleFeeling("حزين")
        #expect(viewModel.feelings == ["حزين"])
    }

    @Test func ideasAreClearedWhenAnswersChange() async {
        let viewModel = ReflectionViewModel(service: MockLLMService(delay: .zero))
        viewModel.selectArea("العمل")
        await viewModel.loadIdeas()
        #expect(viewModel.ideas.isEmpty) // ما فيه تحليل بعد

        await viewModel.generateReflection()
        await viewModel.loadIdeas()
        #expect(viewModel.ideas.count == 3)
        #expect(!viewModel.isLoadingIdeas)

        viewModel.toggleFeeling("متوتر")
        await viewModel.generateReflectionIfNeeded()
        #expect(viewModel.ideas.isEmpty)
    }
}
