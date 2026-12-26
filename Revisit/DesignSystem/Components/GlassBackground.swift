import SwiftUI

/// خلفية زجاجية مثل Sketch: لون شفاف، ولمعة فوق، وحد فاتح، وظل ناعم.
struct GlassBackground: View {
    let radius: CGFloat
    let fill: Gradient
    /// الظل الكبير للبطاقات فقط. الأزرار الصغيرة داخلها ظلها خفيف.
    var isRaised = true

    @Environment(\.appTheme) private var theme

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: radius) }

    var body: some View {
        ZStack {
            shadow

            // اللون، ومعه خط لمعان رفيع على الحافة العلوية
            shape.fill(
                LinearGradient(
                    gradient: fill,
                    startPoint: UnitPoint(x: 0.17, y: -0.08),
                    endPoint: UnitPoint(x: 0.83, y: 1.08)
                )
                .shadow(.inner(color: theme.glassEdge.opacity(0.95), radius: 0, y: 2))
                .shadow(.inner(color: theme.glassSheen.opacity(0.25), radius: 3, x: 2))
                .shadow(.inner(color: theme.glassSheen.opacity(0.25), radius: 2, y: -2))
            )

            // لمعة النصف العلوي
            if isRaised {
                shape.fill(
                    LinearGradient(
                        colors: [theme.glassSheen.opacity(0.55), theme.glassSheen.opacity(0)],
                        startPoint: .top,
                        endPoint: UnitPoint(x: 0.5, y: 0.46)
                    )
                )
            }

            shape.strokeBorder(theme.glassEdge.opacity(0.7), lineWidth: 1)
        }
        .environment(\.layoutDirection, .leftToRight) // عشان ما ينعكس التدرّج في العربي
        .accessibilityHidden(true)
    }

    /// الظل حول البطاقة فقط. نقص الوسط، وإلا يبان الظل من ورا الزجاج ويغمّق لونه.
    private var shadow: some View {
        shape
            .fill(.black)
            .shadow(color: theme.glassShadow.opacity(isRaised ? 0.17 : 0), radius: 22, y: 20)
            .shadow(color: theme.glassShadow.opacity(0.08), radius: 3, y: 2)
            .outsideOnly(shape)
    }
}

/// خلفية مربعات الخيارات: نفس فكرة الزجاج لكن أخف، ولها شكل للخيار المختار.
struct OptionBackground: View {
    let isSelected: Bool
    let radius: CGFloat
    /// زاوية أصغر تحت، عشان البطاقة تشبه فقاعة رسالة.
    var tailRadius: CGFloat?

    @Environment(\.appTheme) private var theme

    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: radius,
            bottomLeadingRadius: radius,
            bottomTrailingRadius: tailRadius ?? radius,
            topTrailingRadius: radius
        )
    }

    private var fill: [Color] {
        isSelected
            ? [theme.selectedTop.opacity(0.95), theme.selected.opacity(0.8)]
            : [theme.glassEdge.opacity(0.72), theme.glassSheen.opacity(0.45)]
    }

    private var shadowColor: Color {
        if isSelected { return theme.selectionBorder.opacity(0.18) }
        return theme == .night ? .black.opacity(0.12) : theme.glassShadow.opacity(0.09)
    }

    var body: some View {
        ZStack {
            shape
                .fill(.black)
                .shadow(color: shadowColor, radius: 15, y: 10)
                .outsideOnly(shape)
            shape.fill(
                LinearGradient(colors: fill, startPoint: .top, endPoint: .bottom)
                    .shadow(.inner(color: theme.glassEdge.opacity(0.95), radius: 0, y: 1.5))
            )
            shape.strokeBorder(
                isSelected ? theme.selectionBorder : theme.glassEdge.opacity(0.7),
                lineWidth: isSelected ? 2 : 1
            )
        }
        .accessibilityHidden(true)
    }
}

private extension View {
    /// يخلي الظل برا الشكل فقط، عشان ما يغمّق الزجاج.
    func outsideOnly(_ shape: some Shape) -> some View {
        mask {
            Rectangle()
                .padding(-80)
                .overlay { shape.blendMode(.destinationOut) }
                .compositingGroup()
        }
    }
}
