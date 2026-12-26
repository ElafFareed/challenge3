import SwiftUI

struct DetailsView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var viewModel = viewModel

        StepScreen("تفاصيل أكثر", step: 3) {
            Text("اختياري: اكتب ما قيل، أو أي تفاصيل تتذكرها.")
                .appText(.body)
            if SafetyChecker.needsHelp(viewModel.details) {
                SafetyCard()
            }
            TextField("مثال: قال المشرف أمام الجميع…", text: $viewModel.details, axis: .vertical)
                .appText(.body)
                .lineLimit(6...)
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
