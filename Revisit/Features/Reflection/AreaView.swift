import SwiftUI

struct AreaView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        StepScreen("أين حدث الموقف؟", step: 1) {
            LazyVGrid(columns: twoColumns, spacing: AppSpacing.s) {
                ForEach(ReflectionArea.all, id: \.name) { area in
                    SelectionCard(LocalizedStringKey(area.name), isSelected: viewModel.area == area.name) {
                        viewModel.selectArea(area.name)
                    }
                }
            }
            PrimaryButton("التالي") { router.push(.situation) }
                .disabled(viewModel.area == nil)
        }
    }
}

#Preview {
    NavigationStack { AreaView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
