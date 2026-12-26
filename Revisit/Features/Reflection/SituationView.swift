import SwiftUI

struct SituationView: View {
    // مفتوحة من صفحة النتيجة: الزر يحفظ ويرجع لها بدل ما يكمل الخطوات
    var isEditing = false

    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    // المستخدم كتب كلام فيه خطر على نفسه
    private var needsHelp: Bool {
        SafetyChecker.needsHelp(viewModel.situationAnswer ?? "")
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        StepScreen("ماذا حدث؟", step: 2, choices: viewModel.areaAnswer, titleStyle: .largeTitle, onBack: isEditing ? cancelEditing : nil) {
            VStack(spacing: AppSpacing.s) {
                ForEach(viewModel.options.situations, id: \.name) { situation in
                    SelectionCard(
                        LocalizedStringKey(situation.name),
                        icon: situation.icon,
                        size: .row,
                        isSelected: viewModel.situation == situation.name
                    ) {
                        viewModel.situation = situation.name
                    }
                }
                OtherAnswerCard(
                    text: $viewModel.otherSituation,
                    isSelected: viewModel.situation == ReflectionArea.otherSituation
                ) {
                    viewModel.situation = ReflectionArea.otherSituation
                }
            }
            if needsHelp { SafetyCard() }
        } bottom: {
            if !needsHelp {
                PrimaryButton(isEditing ? "حفظ والعودة للنتيجة" : "التالي") {
                    if isEditing { router.pop(to: .result) } else { router.push(.details) }
                }
                .disabled(viewModel.situationAnswer == nil)
            }
        }
    }

    private func cancelEditing() {
        viewModel.cancelEditing()
        router.pop(to: .result)
    }
}

#Preview {
    NavigationStack { SituationView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
