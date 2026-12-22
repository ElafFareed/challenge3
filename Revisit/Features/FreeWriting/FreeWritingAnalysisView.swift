import SwiftUI

struct FreeWritingAnalysisView: View {
    var body: some View {
        // TODO: استبدلي هذه الشاشة المؤقتة بتصميم «التحليل» من Sketch.
        PlaceholderScreen(title: "التحليل")
    }
}

#Preview {
    NavigationStack { FreeWritingAnalysisView() }
        .environment(AppRouter())
}
