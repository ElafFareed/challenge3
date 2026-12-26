import SwiftUI

struct DetailsView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var viewModel = viewModel

        StepScreen(LocalizedStringKey(viewModel.options.peopleTitle), step: 3) {
            VStack(spacing: AppSpacing.s) {
                LazyVGrid(columns: twoColumns, spacing: AppSpacing.s) {
                    ForEach(gridPeople, id: \.self) { person in
                        card(person, size: .standard)
                    }
                }
                // إذا العدد فردي، الأخير ياخذ عرض الشاشة
                if let lastPerson {
                    card(lastPerson, size: .wide)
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
                .padding(18)
                .selectable(false, radius: 28)
            if !SafetyChecker.needsHelp(viewModel.details) {
                PrimaryButton("التالي") { router.push(.feelings) }
            }
        }
    }

    private var lastPerson: String? {
        let people = viewModel.options.people
        return people.count.isMultiple(of: 2) ? nil : people.last
    }

    private var gridPeople: [String] {
        viewModel.options.people.filter { $0 != lastPerson }
    }

    private func card(_ person: String, size: SelectionCard.Size) -> some View {
        SelectionCard(
            LocalizedStringKey(person),
            size: size,
            isSelected: viewModel.people.contains(person)
        ) {
            viewModel.togglePerson(person)
        }
    }
}

#Preview {
    NavigationStack { DetailsView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
