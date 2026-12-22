import SwiftUI

struct HomeView: View {
    var body: some View {
        // TODO: استبدلي هذه الشاشة المؤقتة بتصميم «الرئيسية» من Sketch.
        PlaceholderScreen(title: "الرئيسية", next: [
            ("مررت بموقف أريد فهمه", .area),
            ("رسالة أريد فهمها", .message),
            ("أكتب ما حدث بكلماتي", .writeFree),
            ("السجل", .history),
            ("الإعدادات", .settings),
        ])
    }
}

#Preview {
    NavigationStack { HomeView() }
        .environment(AppRouter())
}
