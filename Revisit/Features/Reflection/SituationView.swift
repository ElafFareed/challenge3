import SwiftUI

struct SituationView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    private let other = Situation(name: "موقف آخر", icon: "ellipsis")

    var body: some View {
        StepScreen("ماذا حدث؟", step: 2) {
            VStack(spacing: AppSpacing.s) {
                ForEach(viewModel.options.situations + [other], id: \.name) { situation in
                    SelectionCard(
                        LocalizedStringKey(situation.name),
                        icon: situation.icon,
                        size: .row,
                        isSelected: viewModel.situation == situation.name
                    ) {
                        viewModel.situation = situation.name
                    }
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
