import SwiftUI

struct AreaView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        StepScreen("أين حدث الموقف؟", step: 1) {
            VStack(spacing: AppSpacing.s) {
                LazyVGrid(columns: twoColumns, spacing: AppSpacing.s) {
                    ForEach(ReflectionArea.all.dropLast(), id: \.name) { area in
                        card(area, size: .withIcon)
                    }
                }
                // «مكان آخر» بعرض الشاشة
                if let other = ReflectionArea.all.last {
                    card(other, size: .row)
                }
            }
            PrimaryButton("التالي") { router.push(.situation) }
                .disabled(viewModel.area == nil)
        }
    }

    private func card(_ area: ReflectionArea, size: SelectionCard.Size) -> some View {
        SelectionCard(
            LocalizedStringKey(area.name),
            icon: area.icon,
            size: size,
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
