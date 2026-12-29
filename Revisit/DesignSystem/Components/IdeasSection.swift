import SwiftUI

/// زر «اقتراح حلول» وبطاقة الأفكار، نستخدمها في صفحات التحليل.
struct IdeasSection: View {
    let ideas: [String]
    let error: String?
    let load: () async -> Void

    @Environment(\.appTheme) private var theme
    @State private var isShown = false

    var body: some View {
        if isShown {
            ideasCard
        } else {
            PrimaryButton("اقتراح حلول", icon: "sparkle") {
                isShown = true
                // تكمل حتى لو ضغط «إخفاء»، وتكون جاهزة إذا رجع
                Task { await load() }
            }
        }
    }

    private var ideasCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack {
                Text("أفكار يمكنك تجربتها").appText(.custom(15, .bold, 26))
                Spacer()
                Button("إخفاء") { isShown = false }
                    .appText(.custom(14, .regular, 24))
                    .foregroundStyle(theme.link)
                    .buttonStyle(.plain)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
            }
            if let error = error {
                Text(error).appText(.bodySecondary).foregroundStyle(theme.danger)
                PrimaryButton("حاول مرة أخرى", kind: .secondary) {
                    Task { await load() }
                }
            } else if ideas.isEmpty {
                ProgressView("نفكّر في حلول…")
                    .appText(.bodySecondary)
                    .frame(maxWidth: .infinity, minHeight: 100)
            } else {
                ForEach(ideas, id: \.self) { idea in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Circle().fill(theme.primary).frame(width: 7, height: 7).offset(y: 2)
                        Text(verbatim: idea).appText(.bodySecondary)
                    }
                    .accessibilityElement(children: .combine)
                }
                Text("اقتراحات من الذكاء الاصطناعي، خذ منها ما يناسبك.")
                    .appText(.caption)
                    .foregroundStyle(theme.muted)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(cornerRadius: 22)
                .fill(LinearGradient(
                    colors: [theme.selectedTop.opacity(0.95), theme.selected.opacity(0.8)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .strokeBorder(theme.glassEdge.opacity(0.7), lineWidth: 1)
        }
    }
}
