import SwiftUI

struct DetailsView: View {
    var body: some View {
        // TODO: استبدلي هذه الشاشة المؤقتة بتصميم «التفاصيل» من Sketch.
        PlaceholderScreen(title: "التفاصيل", next: [("التالي", .feelings)])
    }
}

#Preview {
    NavigationStack { DetailsView() }
        .environment(AppRouter())
}
