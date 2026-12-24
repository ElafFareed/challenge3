import SwiftUI

/// SelectionCard("المشرف", isSelected: person == .manager) { person = .manager }
struct SelectionCard: View {
    /// مقاسات البطاقات من التصميم.
    enum Size {
        case standard, withIcon, wide, emotion, tone

        var height: CGFloat {
            switch self {
            case .standard: 74
            case .withIcon: 93
            case .wide, .emotion: 64
            case .tone: 52
            }
        }

        var radius: CGFloat {
            switch self {
            case .standard, .wide: 19
            case .withIcon: 22
            case .emotion: 18
            case .tone: 16
            }
        }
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
            VStack(spacing: AppSpacing.xs) {
                if let icon { Image(systemName: icon).foregroundStyle(theme.link) }
                Text(title)
                    .appText(isSelected ? .custom(16, .semiBold, 26) : .option)
                    .foregroundStyle(theme.ink)
                    .multilineTextAlignment(.center)
            }
            .padding(size == .tone ? 8 : 12)
            .frame(maxWidth: .infinity, minHeight: size.height)
            .selectable(isSelected, radius: size.radius)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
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
            .background(isSelected ? theme.selected : theme.surface, in: .rect(cornerRadius: radius))
            .overlay {
                RoundedRectangle(cornerRadius: radius)
                    .strokeBorder(theme.selectionBorder, lineWidth: isSelected ? 2 : 0)
            }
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

