import SwiftUI

struct WriteFreeView: View {
    var body: some View {
        // TODO: استبدلي هذه الشاشة المؤقتة بتصميم «أكتب ما حدث بكلماتي» من Sketch.
        PlaceholderScreen(title: "أكتب ما حدث بكلماتي", next: [("حلّل", .freeWritingAnalysis)])
    }
}

#Preview {
    NavigationStack { WriteFreeView() }
        .environment(AppRouter())
}
