import SwiftUI

struct DetailsView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    var body: some View {
        @Bindable var viewModel = viewModel

        VStack(alignment: .leading, spacing: 20) {
            Text("ما الذي حدث؟").font(.revisitTitle)
            Text("اكتبي التفاصيل التي ترغبين في تذكّرها.")
                .font(.revisitBody)
                .foregroundStyle(.secondary)
            TextEditor(text: $viewModel.details)
                .frame(minHeight: 180)
                .padding(8)
                .background(Color.secondary.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 14))
            Button("التالي") { router.push(.feelings) }
                .buttonStyle(.borderedProminent)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.revisitBackground)
    }
}

#Preview {
    NavigationStack { DetailsView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
}
