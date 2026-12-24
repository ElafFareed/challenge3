import SwiftUI

struct FeelingsView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    private let feelings = ["قلق", "حزن", "غضب", "ارتباك", "خيبة أمل", "راحة", "فرح", "امتنان"]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("ما المشاعر التي رافقتك؟").font(.revisitTitle)
            Text("يمكنك اختيار أكثر من شعور.")
                .font(.revisitBody)
                .foregroundStyle(.secondary)
            ForEach(feelings, id: \.self) { feeling in
                Button {
                    viewModel.toggleFeeling(feeling)
                } label: {
                    HStack {
                        Text(feeling)
                        Spacer()
                        Image(systemName: viewModel.feelings.contains(feeling) ? "checkmark.circle.fill" : "circle")
                    }
                    .padding()
                    .background(viewModel.feelings.contains(feeling) ? Color.accentColor.opacity(0.15) : Color.secondary.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
            Button("عرض النتيجة") { router.push(.result) }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.feelings.isEmpty)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.revisitBackground)
    }
}

#Preview {
    NavigationStack { FeelingsView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
}
