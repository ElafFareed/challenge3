import SwiftUI

struct ResultView: View {
    var body: some View {
        // TODO: استبدلي هذه الشاشة المؤقتة بتصميم «النتيجة» من Sketch.
        PlaceholderScreen(title: "النتيجة")
    }
}

#Preview {
    NavigationStack { ResultView() }
        .environment(AppRouter())
}
