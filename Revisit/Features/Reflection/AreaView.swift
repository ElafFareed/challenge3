import SwiftUI

struct AreaView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    private let areas = ["العمل", "الدراسة", "العائلة", "الأصدقاء", "مكان عام", "على الجوال", "مكان آخر"]

    var body: some View {
        StepScreen("أين حدث الموقف؟", step: 1) {
            LazyVGrid(columns: twoColumns, spacing: AppSpacing.s) {
                ForEach(areas, id: \.self) { area in
                    SelectionCard(LocalizedStringKey(area), isSelected: viewModel.area == area) {
                        viewModel.area = area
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
