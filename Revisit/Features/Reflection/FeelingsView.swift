import SwiftUI

struct FeelingsView: View {
    // مفتوحة من صفحة النتيجة: الزر يحفظ ويرجع لها بدل ما يكمل الخطوات
    var isEditing = false

    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    private let feelings = ["مرتبك", "محرج", "متوتر", "غاضب", "حزين", "مرهق", "مرتاح", "لم يسمعني أحد"]

    var body: some View {
        StepScreen("ماذا شعرت وقتها؟", step: 4, choices: viewModel.choices, titleStyle: .largeTitle, onBack: isEditing ? cancelEditing : nil) {
            Text("اختر كل ما يناسب، حتى لو بدا متناقضًا.")
                .appText(.body)
            VStack(spacing: AppSpacing.s) {
                LazyVGrid(columns: twoColumns, spacing: AppSpacing.s) {
                    ForEach(feelings, id: \.self) { feeling in
                        card(feeling, size: .emotion)
                    }
                }
                card(AIReflectionRequest.unknownFeeling, size: .wide)
            }
        } bottom: {
            PrimaryButton(isEditing ? "حفظ والعودة للنتيجة" : "عرض ما فهمناه") {
                if isEditing { router.pop(to: .result) } else { router.push(.result) }
            }
            .disabled(viewModel.feelings.isEmpty)
        }
    }

    private func card(_ feeling: String, size: SelectionCard.Size) -> some View {
        SelectionCard(
            LocalizedStringKey(feeling),
            size: size,
            isSelected: viewModel.feelings.contains(feeling)
        ) {
            viewModel.toggleFeeling(feeling)
        }
    }

    private func cancelEditing() {
        viewModel.cancelEditing()
        router.pop(to: .result)
    }
}

#Preview {
    NavigationStack { FeelingsView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
