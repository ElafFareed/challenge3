import SwiftUI

/// اسم الشعور وبجانبه نقطة ملوّنة.
struct EmotionChip: View {
    let title: LocalizedStringKey
    let color: Color

    @Environment(\.appTheme) private var theme

    var body: some View {
        HStack(spacing: AppSpacing.xs) {
            Circle()
                .fill(color)
                .frame(width: 9, height: 9)
            Text(title)
                .appText(.custom(17, .medium, 28))
                .foregroundStyle(theme.ink)
        }
    }
}

#Preview {
    HStack(spacing: 16) {
        EmotionChip(title: "ارتباك", color: AppTheme.calm.confusion)
        EmotionChip(title: "إحراج", color: AppTheme.calm.embarrassment)
        EmotionChip(title: "ضغط", color: AppTheme.calm.pressure)
    }
    .environment(\.layoutDirection, .rightToLeft)
}

