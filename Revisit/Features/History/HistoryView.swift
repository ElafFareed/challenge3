import SwiftUI

struct HistoryView: View {
    var body: some View {
        // TODO: استبدلي هذه الشاشة المؤقتة بتصميم «السجل» من Sketch.
        PlaceholderScreen(title: "السجل")
    }
}

#Preview {
    NavigationStack { HistoryView() }
        .environment(AppRouter())
}
