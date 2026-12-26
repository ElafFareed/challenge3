import SwiftUI

/// SelectionCard("المشرف", isSelected: person == .manager) { person = .manager }
struct SelectionCard: View {
    /// مقاسات البطاقات من التصميم.
    enum Size {
        case standard, withIcon, row, wide, emotion, tone

        var height: CGFloat {
            switch self {
            case .standard: 74
            case .withIcon, .emotion: 93
            case .row: 56
            case .wide: 64
            case .tone: 52
            }
        }

        var radius: CGFloat { self == .tone ? 20 : 22 }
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
            .padding(size == .tone ? 8 : 12)
            .frame(maxWidth: .infinity, minHeight: size.height)
            .selectable(isSelected, radius: size.radius)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var label: some View {
        Text(title)
            .appText(isSelected || icon != nil ? .custom(16, .semiBold, 26) : .option)
            .foregroundStyle(theme.ink)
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

