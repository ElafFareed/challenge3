import SwiftUI

struct AreaView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    // المستخدم كتب كلام فيه خطر على نفسه
    private var needsHelp: Bool {
        SafetyChecker.needsHelp(viewModel.areaAnswer ?? "")
    }

    var body: some View {
        @Bindable var viewModel = viewModel

        StepScreen("أين حدث الموقف؟", step: 1) {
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
            if needsHelp {
                SafetyCard()
            } else {
                PrimaryButton("التالي") { router.push(.situation) }
                    .disabled(viewModel.areaAnswer == nil)
            }
        }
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
