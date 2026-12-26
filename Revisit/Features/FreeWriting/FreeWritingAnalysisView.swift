import SwiftUI

struct FreeWritingAnalysisView: View {
    @Environment(FreeWritingViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router
    @Environment(\.appTheme) private var theme

    var body: some View {
        StepScreen("تحليل الموقف") {
            Text("قراءة مقترحة للتحقق منها، وليست الإجابة الصحيحة.")
                .appText(.body)
            if viewModel.isLoading {
                ProgressView("نحلّل الموقف… قد يستغرق هذا نصف دقيقة.").frame(maxWidth: .infinity, minHeight: 160)
            } else if let error = viewModel.errorMessage {
                Text(error)
                    .appText(.body)
                    .foregroundStyle(theme.danger)
            } else if let analysis = viewModel.analysis {
                Text(analysis)
                    .appText(.bodyLarge)
                    .appCard()
            }

            PrimaryButton("إعادة التحليل", icon: "arrow.clockwise", kind: .secondary) {
                Task { await viewModel.analyze() }
            }
            .disabled(viewModel.isLoading || !viewModel.canAnalyze)
            PrimaryButton("العودة للرئيسية") { router.popToRoot() }
        }
        .task { await viewModel.analyze() }
    }
}

#Preview {
    NavigationStack { FreeWritingAnalysisView() }
        .environment(AppRouter())
        .environment(FreeWritingViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
