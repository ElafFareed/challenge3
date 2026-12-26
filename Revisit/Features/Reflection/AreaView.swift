import SwiftUI

struct AreaView: View {
    // مفتوحة من صفحة النتيجة: الزر يحفظ ويرجع لها بدل ما يكمل الخطوات
    var isEditing = false

    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    // المستخدم كتب كلام فيه خطر على نفسه
    private var needsHelp: Bool {
        SafetyChecker.needsHelp(viewModel.areaAnswer ?? "")
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        StepScreen("أين حدث الموقف؟", step: 1, titleStyle: .largeTitle, onBack: isEditing ? cancelEditing : nil) {
            VStack(spacing: AppSpacing.s) {
                LazyVGrid(columns: twoColumns, spacing: AppSpacing.s) {
                    ForEach(ReflectionArea.all.dropLast(), id: \.name) { area in
                        card(area)
                    }
                }
                OtherAnswerCard(
                    text: $viewModel.otherArea,
                    isSelected: viewModel.area == ReflectionArea.other
                ) {
                    viewModel.selectArea(ReflectionArea.other)
                }
            }
            if needsHelp { SafetyCard() }
        } bottom: {
            if !needsHelp {
                nextButton.disabled(viewModel.areaAnswer == nil)
            }
        }
    }

    @ViewBuilder
    private var nextButton: some View {
        if !isEditing {
            PrimaryButton("التالي") { router.push(.situation) }
        } else if viewModel.situationAnswer == nil {
            // اختار مجال جديد، فلازم يختار «ماذا حدث؟» من جديد
            PrimaryButton("التالي") { router.push(.editSituation) }
        } else {
            PrimaryButton("حفظ والعودة للنتيجة") { router.pop(to: .result) }
        }
    }

    private func cancelEditing() {
        viewModel.cancelEditing()
        router.pop(to: .result)
    }

    private func card(_ area: ReflectionArea) -> some View {
        SelectionCard(
            LocalizedStringKey(area.name),
            icon: area.icon,
            size: .withIcon,
            isSelected: viewModel.area == area.name
        ) {
            viewModel.selectArea(area.name)
        }
    }
}

#Preview {
    NavigationStack { AreaView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
