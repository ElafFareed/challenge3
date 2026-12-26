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
            .mask {
                Rectangle()
                    .padding(-80)
                    .overlay { shape.blendMode(.destinationOut) }
                    .compositingGroup()
            }
    }
}
