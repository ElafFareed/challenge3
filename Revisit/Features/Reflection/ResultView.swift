import SwiftUI

struct ResultView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router
    @Environment(\.appTheme) private var theme

    var body: some View {
        StepScreen("ما فهمناه") {
            if viewModel.isLoading {
                ProgressView().frame(maxWidth: .infinity, minHeight: 160)
            } else if let error = viewModel.errorMessage {
                Text(error)
                    .appText(.body)
                    .foregroundStyle(theme.danger)
            } else if let reflection = viewModel.reflection {
                VStack(alignment: .leading, spacing: AppSpacing.s) {
                    Text("قراءة محتملة")
                        .appText(.caption)
                        .foregroundStyle(theme.muted)
                    Text(reflection).appText(.bodyLarge)
                }
                .appCard()
            }

            PrimaryButton("إعادة المحاولة", icon: "arrow.clockwise", kind: .secondary) {
                Task { await viewModel.generateReflection() }
            }
            .disabled(viewModel.isLoading)
            PrimaryButton("العودة للرئيسية") { router.popToRoot() }
        }
        .task { await viewModel.generateReflection() }
    }
}

#Preview {
    NavigationStack { ResultView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
