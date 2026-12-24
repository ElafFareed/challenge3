import SwiftUI

struct ResultView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        VStack(spacing: 20) {
            Text("النتيجة").font(.revisitTitle)
            if viewModel.isLoading {
                ProgressView()
            } else if let error = viewModel.errorMessage {
                Text(error).font(.revisitBody)
            } else if let reflection = viewModel.reflection {
                Text(reflection).font(.revisitBody)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button("إعادة المحاولة") {
                Task { await viewModel.generateReflection() }
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isLoading)
            Button("العودة للرئيسية") { router.popToRoot() }
                .buttonStyle(.bordered)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.revisitBackground)
        .task { await viewModel.generateReflection() }
    }
}

#Preview {
    NavigationStack { ResultView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
}
