import SwiftUI

enum AppSpacing {
    static let xs: CGFloat = 8
    static let s: CGFloat = 12
    static let m: CGFloat = 16
    static let l: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
    static let screenSide: CGFloat = 26
}

/// PrimaryButton("التالي") { ... }
/// PrimaryButton("إلغاء", kind: .secondary) { ... }
struct PrimaryButton: View {
    enum Kind {
        case primary, secondary, glass, brand, danger
        case selected // زجاجي أزرق بحد واضح
        case tile     // زجاجي صغير داخل البطاقات
        case dashed   // حد متقطع، للزر اللي ما يشتغل بعد
    }

    let title: LocalizedStringKey
    var icon: String?
    var kind: Kind
    let action: () -> Void

    @Environment(\.appTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    init(
        _ title: LocalizedStringKey,
        icon: String? = nil,
        kind: Kind = .primary,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.kind = kind
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.xs) {
                if let icon { Image(systemName: icon) }
                Text(title).appText(isSmall ? .option : .button)
            }
            .foregroundStyle(textColor)
            .padding(.horizontal, AppSpacing.m)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: isSmall ? 48 : 54)
            .background {
                switch kind {
                case .glass: OptionBackground(isSelected: false, radius: 27)
                case .selected: OptionBackground(isSelected: true, radius: 27)
                case .tile: OptionBackground(isSelected: false, radius: 20)
                case .dashed: DashedBackground()
                default: RoundedRectangle(cornerRadius: 27).fill(fill)
                }
            }
            .contentShape(.rect(cornerRadius: 27))
        }
        .buttonStyle(PressStyle())
        .opacity(isEnabled || kind == .dashed ? 1 : 0.48)
    }

    private var isSmall: Bool { kind == .secondary || kind == .tile }

    private var textColor: Color {
        switch kind {
        case .primary, .brand: theme.onPrimary
        case .secondary, .tile: theme.ink
        case .glass, .selected: theme.link
        case .dashed: theme.muted
        case .danger: theme.onDanger
        }
    }

    private var fill: AnyShapeStyle {
        switch kind {
        case .primary: AnyShapeStyle(theme.primary)
        case .secondary: AnyShapeStyle(theme.secondary)
        case .glass, .selected, .tile, .dashed: AnyShapeStyle(.clear)
        case .danger: AnyShapeStyle(theme.danger)
        case .brand: AnyShapeStyle(LinearGradient(
            colors: [Color(.brandBlue), Color(.brandAccent)],
            startPoint: UnitPoint(x: 0, y: 0.5),
            endPoint: UnitPoint(x: 1, y: 0.5)
        ))
        }
    }
}

/// يخفّف الزر وقت الضغط فقط. الستايل الجاهز ‎.plain‎ يبهّت الزر المعطّل زيادة.
private struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.7 : 1)
    }
}

/// خلفية فاتحة بحد متقطع.
struct DashedBackground: View {
    @Environment(\.appTheme) private var theme

    var body: some View {
        RoundedRectangle(cornerRadius: 27)
            .fill(theme.surface)
            .strokeBorder(theme.hint.opacity(0.7), style: StrokeStyle(lineWidth: 1, dash: [6, 4]))
    }
}

/// زر دائري زجاجي: ٤٤ للرجوع، و٤٦ للمظهر والسجل.
struct CircleIconButton: View {
    let icon: String
    let label: LocalizedStringKey
    var size: CGFloat = 44
    var isLink = false // أيقونة زرقاء، مثل زر «لصق»
    let action: () -> Void

    @Environment(\.appTheme) private var theme

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .foregroundStyle(isLink ? theme.link : theme.ink)
                .frame(width: size, height: size)
                .contentShape(.circle)
                .glassEffect(.regular.interactive(), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

extension View {
    /// يحط المحتوى داخل بطاقة.
    func appCard(radius: CGFloat = 24) -> some View {
        modifier(AppCard(radius: radius))
    }
}

private struct AppCard: ViewModifier {
    let radius: CGFloat
    @Environment(\.appTheme) private var theme

    func body(content: Content) -> some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.surface, in: .rect(cornerRadius: radius))
    }
}

#Preview("هادئ") {
    VStack(spacing: 12) {
        PrimaryButton("التالي") {}
        PrimaryButton("التالي") {}.disabled(true)
        PrimaryButton("إعادة صياغة", kind: .secondary) {}
        PrimaryButton("ابدأ", kind: .brand) {}
        CircleIconButton(icon: "chevron.backward", label: "رجوع") {}
    }
    .padding()
    .environment(\.layoutDirection, .rightToLeft)
}

#Preview("جليدي") {
    VStack(spacing: 12) {
        PrimaryButton("التالي") {}
        PrimaryButton("التالي") {}.disabled(true)
        PrimaryButton("إعادة صياغة", kind: .secondary) {}
        PrimaryButton("ابدأ", kind: .brand) {}
        CircleIconButton(icon: "chevron.backward", label: "رجوع") {}
    }
    .padding()
    .background { AppBackground() }
    .environment(\.appTheme, .ice)
    .environment(\.layoutDirection, .rightToLeft)
}

#Preview("ليلي") {
    VStack(spacing: 12) {
        PrimaryButton("التالي") {}
        PrimaryButton("التالي") {}.disabled(true)
        PrimaryButton("إعادة صياغة", kind: .secondary) {}
        PrimaryButton("ابدأ", kind: .brand) {}
        CircleIconButton(icon: "chevron.backward", label: "رجوع") {}
    }
    .padding()
    .background { AppBackground() }
    .environment(\.appTheme, .night)
    .environment(\.layoutDirection, .rightToLeft)
    .preferredColorScheme(.dark)
}

