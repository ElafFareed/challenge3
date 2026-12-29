import SwiftUI

/// SelectionCard("المشرف", isSelected: person == .manager) { person = .manager }
struct SelectionCard: View {
    /// مقاسات البطاقات من التصميم.
    enum Size {
        case standard, withIcon, row, wide, emotion, tone, small

        var height: CGFloat {
            switch self {
            case .standard: 74
            case .withIcon: 93
            case .emotion: 78
            case .row, .small: 56
            case .wide: 64
            case .tone: 52
            }
        }

        var radius: CGFloat { self == .tone || self == .small ? 20 : 22 }
    }

    let title: LocalizedStringKey
    var icon: String?
    var size: Size
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.appTheme) private var theme

    init(
        _ title: LocalizedStringKey,
        icon: String? = nil,
        size: Size = .standard,
        isSelected: Bool,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.size = size
        self.isSelected = isSelected
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Group {
                if size == .row {
                    // صف: الأيقونة ثم الكلام، من جهة اليمين في العربي
                    HStack(spacing: AppSpacing.s) {
                        iconTile
                        label.multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 6)
                } else {
                    VStack(spacing: AppSpacing.xs) {
                        iconTile
                        label.multilineTextAlignment(.center)
                    }
                }
            }
            .padding(size == .tone || size == .small ? 8 : 12)
            // الصغيرة تاخذ نفس طول جارتها لو كلامها سطرين
            .frame(maxWidth: .infinity, minHeight: size.height, maxHeight: size == .small ? .infinity : nil)
            .selectable(isSelected, radius: size.radius)
        }
        .buttonStyle(ChoiceButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var label: some View {
        Text(title)
            .appText(textStyle)
            .foregroundStyle(theme.ink)
    }

    private var textStyle: AppTextStyle {
        if size == .small { return .custom(14.5, .semiBold, 20) }
        return isSelected || icon != nil ? .custom(16, .semiBold, 26) : .option
    }

    @ViewBuilder
    private var iconTile: some View {
        if let icon {
            Image(systemName: icon)
                .font(.system(size: 15))
                .symbolRenderingMode(.monochrome)
                .foregroundStyle(theme.link)
                .frame(width: 32, height: 32)
                .background(theme.iconTile, in: .rect(cornerRadius: 11))
                .accessibilityHidden(true)
        }
    }
}

extension View {
    /// خلفية وحد الخيار، حسب هل هو مختار أو لا.
    func selectable(_ isSelected: Bool, radius: CGFloat) -> some View {
        modifier(SelectableStyle(isSelected: isSelected, radius: radius))
    }
}

/// زر الاختيارات: يبهت وقت الضغط فقط.
/// النظام يحرّك كل شيء داخل الزر المضغوط، فلما يتغير حجم الخط ينزلق الزر وتتكرر كلمته.
/// لذلك نوقف الحركة داخله، ويتغير مع باقي الصفحة.
struct ChoiceButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
            .transaction { $0.animation = nil }
    }
}

private struct SelectableStyle: ViewModifier {
    let isSelected: Bool
    let radius: CGFloat
    @Environment(\.appTheme) private var theme

    func body(content: Content) -> some View {
        content
            .background { OptionBackground(isSelected: isSelected, radius: radius) }
            .contentShape(.rect(cornerRadius: radius))
    }
}

#Preview("هادئ") {
    @Previewable @State var selected = 0
    HStack(spacing: 12) {
        SelectionCard("المشرف", isSelected: selected == 0) { selected = 0 }
        SelectionCard("زميل", isSelected: selected == 1) { selected = 1 }
    }
    .padding()
    .background { AppBackground() }
    .environment(\.layoutDirection, .rightToLeft)
}

#Preview("جليدي") {
    @Previewable @State var selected = 0
    HStack(spacing: 12) {
        SelectionCard("المشرف", isSelected: selected == 0) { selected = 0 }
        SelectionCard("زميل", isSelected: selected == 1) { selected = 1 }
    }
    .padding()
    .background { AppBackground() }
    .environment(\.appTheme, .ice)
    .environment(\.layoutDirection, .rightToLeft)
}

#Preview("ليلي") {
    @Previewable @State var selected = 0
    HStack(spacing: 12) {
        SelectionCard("المشرف", isSelected: selected == 0) { selected = 0 }
        SelectionCard("زميل", isSelected: selected == 1) { selected = 1 }
    }
    .padding()
    .background { AppBackground() }
    .environment(\.appTheme, .night)
    .environment(\.layoutDirection, .rightToLeft)
    .preferredColorScheme(.dark)
}

