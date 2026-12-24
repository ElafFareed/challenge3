import SwiftUI

struct FreeWritingAnalysisView: View {
    @Environment(FreeWritingViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        VStack(spacing: 20) {
            Text("التحليل").font(.revisitTitle)
            if viewModel.isLoading {
                ProgressView()
            } else if let error = viewModel.errorMessage {
                Text(error).font(.revisitBody)
            } else if let analysis = viewModel.analysis {
                Text(analysis).font(.revisitBody)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button("إعادة التحليل") {
                Task { await viewModel.analyze() }
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isLoading || !viewModel.canAnalyze)
            Button("العودة للرئيسية") { router.popToRoot() }
                .buttonStyle(.bordered)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.revisitBackground)
        .task { await viewModel.analyze() }
    }
}

#Preview {
    NavigationStack { FreeWritingAnalysisView() }
        .environment(AppRouter())
        .environment(FreeWritingViewModel())
}
