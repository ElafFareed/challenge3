import SwiftUI

struct AreaView: View {
    var body: some View {
        // TODO: استبدلي هذه الشاشة المؤقتة بتصميم «المجال» من Sketch.
        PlaceholderScreen(title: "المجال", next: [("التالي", .situation)])
    }
}

#Preview {
    NavigationStack { AreaView() }
        .environment(AppRouter())
}
