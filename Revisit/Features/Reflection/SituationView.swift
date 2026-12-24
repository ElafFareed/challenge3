import SwiftUI

struct SituationView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    private let situations = ["حدث خلاف", "شعرت بالتجاهل", "واجهت ضغطًا", "تلقيت خبرًا", "حدث شيء آخر"]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("ما نوع الموقف؟").font(.revisitTitle)
            ForEach(situations, id: \.self) { situation in
                Button {
                    viewModel.situation = situation
                } label: {
                    HStack {
                        Text(situation)
                        Spacer()
                        if viewModel.situation == situation { Image(systemName: "checkmark.circle.fill") }
                    }
                    .padding()
                    .background(viewModel.situation == situation ? Color.accentColor.opacity(0.15) : Color.secondary.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
            Button("التالي") { router.push(.details) }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.situation == nil)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.revisitBackground)
    }
}

#Preview {
    NavigationStack { SituationView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
}
