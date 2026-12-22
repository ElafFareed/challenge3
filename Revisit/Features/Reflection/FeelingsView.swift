import SwiftUI

struct FeelingsView: View {
    var body: some View {
        // TODO: استبدلي هذه الشاشة المؤقتة بتصميم «المشاعر» من Sketch.
        PlaceholderScreen(title: "المشاعر", next: [("التالي", .result)])
    }
}

#Preview {
    NavigationStack { FeelingsView() }
        .environment(AppRouter())
}
