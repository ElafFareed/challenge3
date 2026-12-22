import SwiftUI

struct SettingsView: View {
    var body: some View {
        // TODO: استبدلي هذه الشاشة المؤقتة بتصميم «الإعدادات» من Sketch.
        PlaceholderScreen(title: "الإعدادات")
    }
}

#Preview {
    NavigationStack { SettingsView() }
        .environment(AppRouter())
}
