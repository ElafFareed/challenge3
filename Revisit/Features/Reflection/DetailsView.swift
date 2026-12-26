import SwiftUI

struct DetailsView: View {
    // مفتوحة من صفحة النتيجة: الزر يحفظ ويرجع لها بدل ما يكمل الخطوات
    var isEditing = false

    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var viewModel = viewModel

        StepScreen(LocalizedStringKey(viewModel.options.peopleTitle), step: 3, choices: viewModel.choices, onBack: isEditing ? cancelEditing : nil) {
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
        } bottom: {
            if !SafetyChecker.needsHelp(viewModel.details) {
                PrimaryButton(isEditing ? "حفظ والعودة للنتيجة" : "التالي") {
                    if isEditing { router.pop(to: .result) } else { router.push(.feelings) }
                }
            }
        }
    }

    private func cancelEditing() {
        viewModel.cancelEditing()
        router.pop(to: .result)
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
