import SwiftUI

struct WriteFreeView: View {
    @Environment(FreeWritingViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var viewModel = viewModel

        StepScreen("أكتب ما حدث بكلماتي") {
            if SafetyChecker.needsHelp(viewModel.text) {
                SafetyCard()
            }
            TextField("اكتب ما حدث…", text: $viewModel.text, axis: .vertical)
                .appText(.body)
                .lineLimit(8...)
                .appCard(radius: 22)
            if !SafetyChecker.needsHelp(viewModel.text) {
                PrimaryButton("التالي") { router.push(.freeWritingAnalysis) }
                    .disabled(!viewModel.canAnalyze)
            }
        }
    }
}

#Preview {
    NavigationStack { WriteFreeView() }
        .environment(AppRouter())
        .environment(FreeWritingViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
