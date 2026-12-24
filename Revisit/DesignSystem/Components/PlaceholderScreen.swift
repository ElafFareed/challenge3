import SwiftUI

/// شاشة مؤقتة تعرض العنوان وأزرار الانتقال، حتى تُكتب الشاشة الحقيقية.
struct PlaceholderScreen: View {
    @Environment(AppRouter.self) private var router
    @Environment(\.appTheme) private var theme
    let title: String
    var next: [(label: String, route: Route)] = []

    var body: some View {
        VStack(spacing: 16) {
            Text(title)
                .appText(.screenTitle)
                .foregroundStyle(theme.ink)
            ForEach(next.indices, id: \.self) { i in
                Button(next[i].label) { router.push(next[i].route) }
                    .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { AppBackground() }
    }
}

#Preview("هادئ") {
    PlaceholderScreen(title: "المجال", next: [("التالي", .situation)])
        .environment(AppRouter())
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("جليدي") {
    PlaceholderScreen(title: "المجال", next: [("التالي", .situation)])
        .environment(AppRouter())
        .environment(\.appTheme, .ice)
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("ليلي") {
    PlaceholderScreen(title: "المجال", next: [("التالي", .situation)])
        .environment(AppRouter())
        .environment(\.appTheme, .night)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
