import SwiftUI

struct AreaView: View {
    @Environment(ReflectionViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router

    private let areas = ["العمل", "العائلة", "الأصدقاء", "العلاقات", "الدراسة", "أمر آخر"]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("ما المجال المرتبط بالموقف؟").font(.revisitTitle)
            ForEach(areas, id: \.self) { area in
                Button {
                    viewModel.area = area
                } label: {
                    HStack {
                        Text(area)
                        Spacer()
                        if viewModel.area == area { Image(systemName: "checkmark.circle.fill") }
                    }
                    .padding()
                    .background(viewModel.area == area ? Color.accentColor.opacity(0.15) : Color.secondary.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
            }
            Button("التالي") { router.push(.situation) }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.area == nil)
            Spacer()
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.revisitBackground)
    }
}

#Preview {
    NavigationStack { AreaView() }
        .environment(AppRouter())
        .environment(ReflectionViewModel())
}
