import SwiftUI

struct ResultView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router
    @Environment(\.appTheme) private var theme

    // يزيد مع كل ضغطة على «تحليل آخر» أو «حاول مرة أخرى»
    @State private var attempt = 0
    // آخر ضغطة نفّذناها، عشان الرجوع من التعديل ما ينحسب ضغطة جديدة
    @State private var handledAttempt = 0

    var body: some View {
        StepScreen("ما فهمناه", titleStyle: .largeTitle, onDone: { router.popToRoot() }) {
            VStack(alignment: .leading, spacing: AppSpacing.xl) {
                readingCard
                if viewModel.reflection != nil {
                    IdeasSection(ideas: viewModel.ideas, error: viewModel.ideasError) {
                        await viewModel.loadIdeas()
                    }
                }
                editSection
            }
            .padding(.top, -20) // البطاقة قريبة من العنوان مثل Sketch
        }
        .task(id: attempt) {
            if attempt == handledAttempt {
                await viewModel.generateReflectionIfNeeded()
            } else {
                handledAttempt = attempt
                await viewModel.showAnotherReading()
            }
        }
    }

    private var readingCard: some View {
        VStack(alignment: .leading, spacing: 14) {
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
                ProgressView("نحلّل الموقف… قد يستغرق هذا نصف دقيقة.")
                    .appText(.bodySecondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: 108)
            } else if let error = viewModel.errorMessage {
                Text(error)
                    .appText(.body)
                    .foregroundStyle(theme.danger)
                    .frame(minHeight: 108, alignment: .top)
            } else if let reflection = viewModel.reflection {
                Text(reflection)
                    .appText(.custom(18, .semiBold, 31)) // أصغر من Sketch، لأن التحليل صار ثلاث فقرات
                    .frame(minHeight: 108, alignment: .top)
            }

            PrimaryButton(
                viewModel.errorMessage == nil ? "تحليل آخر" : "حاول مرة أخرى",
                icon: "arrow.triangle.2.circlepath",
                kind: .selected
            ) {
                attempt += 1
            }
            .disabled(viewModel.isLoading)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { OptionBackground(isSelected: false, radius: 30) }
    }

    private var editSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Text("تعديل ما اخترته").appText(.custom(17, .bold, 29))
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    editButton("أين حدث", route: .editArea)
                    editButton("ماذا حدث", route: .editSituation)
                    editButton(viewModel.options.peopleTitle, route: .editDetails)
                }
                HStack(spacing: 10) {
                    editButton(viewModel.options.wordsTitle, route: .editDetails)
                    editButton("ماذا شعرت", route: .editFeelings)
                }
            }
        }
    }

    // يفتح الخطوة للتعديل، وبعد الحفظ يرجع هنا
    private func editButton(_ title: String, route: Route) -> some View {
        // نفس عنوان الخطوة بدون علامة الاستفهام
        SelectionCard(LocalizedStringKey(title.replacingOccurrences(of: "؟", with: "")), size: .small, isSelected: false) {
            router.push(route)
        }
    }
}

#Preview {
    NavigationStack { ResultView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
