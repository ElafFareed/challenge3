import SwiftUI

struct SituationView: View {
    var body: some View {
        // TODO: استبدلي هذه الشاشة المؤقتة بتصميم «الموقف» من Sketch.
        PlaceholderScreen(title: "الموقف", next: [("التالي", .details)])
    }
}

#Preview {
    NavigationStack { SituationView() }
        .environment(AppRouter())
}
