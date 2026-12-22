import SwiftUI

/// شاشة مؤقتة تعرض العنوان وأزرار الانتقال، حتى تُكتب الشاشة الحقيقية.
struct PlaceholderScreen: View {
    @Environment(AppRouter.self) private var router
    let title: String
    var next: [(label: String, route: Route)] = []

    var body: some View {
        VStack(spacing: 16) {
            Text(title).font(.revisitTitle)
            ForEach(next.indices, id: \.self) { i in
                Button(next[i].label) { router.push(next[i].route) }
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.revisitBackground)
    }
}
