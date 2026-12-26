import SwiftUI

struct ResultView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router
    @Environment(\.appTheme) private var theme

    // يزيد مع كل ضغطة على «تحليل آخر» أو «حاول مرة أخرى»
    @State private var attempt = 0

    var body: some View {
        StepScreen("ما فهمناه", onDone: { router.popToRoot() }) {
            readingCard
            editSection
        }
        .task(id: attempt) {
            if attempt == 0 {
                await viewModel.generateReflection()
            } else {
                await viewModel.showAnotherReading()
            }
        }
    }

    private var readingCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            HStack {
                Label("تحليلات محتملة", systemImage: "sparkle")
                Spacer()
                if !viewModel.readings.isEmpty {
                    Text("القراءة \(viewModel.readingIndex + 1) من \(viewModel.readings.count)")
                }
            }
            .appText(.caption)
            .foregroundStyle(theme.muted)

            if viewModel.isLoading {
                ProgressView("نحلّل الموقف… قد يستغرق هذا نصف دقيقة.").frame(maxWidth: .infinity, minHeight: 108)
            } else if let reflection = viewModel.reflection {
                Text(reflection)
                    .appText(.custom(21, .semiBold, 36))
                    .frame(minHeight: 108, alignment: .top)
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .appText(.bodySecondary)
                    .foregroundStyle(theme.danger)
            }

            PrimaryButton(
                viewModel.errorMessage == nil ? "تحليل آخر" : "حاول مرة أخرى",
                icon: "arrow.clockwise",
                kind: .secondary
            ) {
                attempt += 1
            }
            .disabled(viewModel.isLoading)
        }
        .appCard()
    }

    private var editSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Text("تعديل ما اخترته").appText(.button)
            LazyVGrid(columns: twoColumns, spacing: AppSpacing.s) {
                editButton("أين حدث؟", route: .area)
                editButton("ماذا حدث؟", route: .situation)
                editButton(LocalizedStringKey(viewModel.options.peopleTitle), route: .details)
                editButton("ماذا شعرت؟", route: .feelings)
            }
        }
    }

    // يرجع لنفس الخطوة، والإجابات القديمة تبقى محفوظة
    private func editButton(_ title: LocalizedStringKey, route: Route) -> some View {
        SelectionCard(title, size: .wide, isSelected: false) {
            router.pop(to: route)
        }
    }
}

#Preview {
    NavigationStack { ResultView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
