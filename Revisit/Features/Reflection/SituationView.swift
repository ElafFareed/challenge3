import SwiftUI

struct SituationView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    private let situations = [
        "تغيّرت الخطة فجأة",
        "كلام لم أفهم المقصود منه",
        "طلب أو مهمة جديدة",
        "مكان مزدحم أو صاخب",
        "موقف آخر"
    ]

    var body: some View {
        StepScreen("ماذا حدث؟", step: 2) {
            ForEach(situations, id: \.self) { situation in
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
