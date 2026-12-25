import SwiftUI

struct SituationView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        StepScreen("ماذا حدث؟", step: 2) {
            ForEach(viewModel.options.situations + ["موقف آخر"], id: \.self) { situation in
                SelectionCard(
                    LocalizedStringKey(situation),
                    size: .wide,
                    isSelected: viewModel.situation == situation
                ) {
                    viewModel.situation = situation
                }
            }
            PrimaryButton("التالي") { router.push(.details) }
                .disabled(viewModel.situation == nil)
        }
    }
}

#Preview {
    NavigationStack { SituationView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
