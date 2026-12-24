import SwiftUI

struct WriteFreeView: View {
    @Environment(FreeWritingViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(alignment: .leading, spacing: 20) {
            Text("أكتب ما حدث بكلماتي").font(.revisitTitle)
            TextEditor(text: $viewModel.text)
                .frame(minHeight: 220)
                .padding(8)
                .background(Color.secondary.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            Button("حلّل") { router.push(.freeWritingAnalysis) }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canAnalyze)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.revisitBackground)
    }
}

#Preview {
    NavigationStack { WriteFreeView() }
        .environment(AppRouter())
        .environment(FreeWritingViewModel())
}
