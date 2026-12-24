import SwiftUI

struct FeelingsView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    private let feelings = ["مرتبك", "محرج", "متوتر", "غاضب", "حزين", "مرهق", "مرتاح", "لم يسمعني أحد"]

    var body: some View {
        StepScreen("ماذا شعرت وقتها؟", step: 4) {
            Text("اختر كل ما يناسب، حتى لو بدا متناقضًا.")
                .appText(.body)
            LazyVGrid(columns: twoColumns, spacing: AppSpacing.s) {
                ForEach(feelings, id: \.self) { feeling in
                    SelectionCard(
                        LocalizedStringKey(feeling),
                        size: .emotion,
                        isSelected: viewModel.feelings.contains(feeling)
                    ) {
                        viewModel.toggleFeeling(feeling)
                    }
                }
            }
            PrimaryButton("عرض ما فهمناه") { router.push(.result) }
                .disabled(viewModel.feelings.isEmpty)
        }
    }
}

#Preview {
    NavigationStack { FeelingsView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
