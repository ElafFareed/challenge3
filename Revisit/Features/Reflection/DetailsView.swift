import SwiftUI

struct DetailsView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var viewModel = viewModel

        StepScreen(LocalizedStringKey(viewModel.options.peopleTitle), step: 3) {
            LazyVGrid(columns: twoColumns, spacing: AppSpacing.s) {
                ForEach(viewModel.options.people, id: \.self) { person in
                    SelectionCard(
                        LocalizedStringKey(person),
                        isSelected: viewModel.people.contains(person)
                    ) {
                        viewModel.togglePerson(person)
                    }
                }
            }
            HStack {
                Text(LocalizedStringKey(viewModel.options.wordsTitle))
                    .appText(.bodyLarge)
                Text("(اختياري)")
                    .appText(.caption)
            }
            if SafetyChecker.needsHelp(viewModel.details) {
                SafetyCard()
            }
            TextField("اكتب ما تتذكره، أو اتركه فارغًا", text: $viewModel.details, axis: .vertical)
                .appText(.body)
                .lineLimit(4...)
                .appCard(radius: 22)
            if !SafetyChecker.needsHelp(viewModel.details) {
                PrimaryButton("التالي") { router.push(.feelings) }
            }
        }
    }
}

#Preview {
    NavigationStack { DetailsView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
