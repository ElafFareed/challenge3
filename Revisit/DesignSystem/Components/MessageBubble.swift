import SwiftUI

/// فقاعة محادثة مثل تطبيقات الشات: اللي وصلني في جهة، وردّي في الجهة الثانية بالأزرق.
struct MessageBubble<Content: View>: View {
    let isMine: Bool
    @ViewBuilder let content: Content

    @Environment(\.appTheme) private var theme

    private var shape: UnevenRoundedRectangle {
        // الزاوية الصغيرة تحت، جهة صاحب الرسالة
        UnevenRoundedRectangle(
            topLeadingRadius: 24,
            bottomLeadingRadius: isMine ? 24 : 6,
            bottomTrailingRadius: isMine ? 6 : 24,
            topTrailingRadius: 24
        )
    }

    private var fill: [Color] {
        isMine
            ? [theme.selectedTop.opacity(0.95), theme.selected.opacity(0.8)]
            : [theme.glassEdge.opacity(0.72), theme.glassSheen.opacity(0.45)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(isMine ? "ردّي" : "وصلتني")
                .appText(.custom(13, .semiBold, 22))
                .foregroundStyle(theme.muted)
            content
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background {
            shape.fill(LinearGradient(colors: fill, startPoint: .top, endPoint: .bottom))
            shape.strokeBorder(theme.glassEdge.opacity(0.7), lineWidth: 1)
        }
    }
}

/// محادثة للقراءة فقط. إذا كانت طويلة نعرض آخر رسالتين، والباقي بضغطة.
struct ConversationView: View {
    let messages: [ChatMessage]

    @State private var showsAll = false
    @Environment(\.appTheme) private var theme

    private var visible: [ChatMessage] { showsAll ? messages : messages.suffix(2) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if messages.count > 2 {
                Button(showsAll ? "إخفاء الرسائل السابقة" : "عرض المحادثة كاملة") { showsAll.toggle() }
                    .appText(.custom(14, .regular, 24))
                    .foregroundStyle(theme.link)
                    .buttonStyle(.plain)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(.rect)
            }
            ForEach(visible) { message in
                MessageBubble(isMine: message.isMine) {
                    Text(verbatim: message.trimmedText).appText(.custom(17, .regular, 27))
                }
                .padding(message.isMine ? .leading : .trailing, 44)
                .frame(maxWidth: .infinity, alignment: message.isMine ? .trailing : .leading)
                .accessibilityElement(children: .combine)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    ConversationView(messages: [
        ChatMessage(isMine: false, text: "وينك؟"),
        ChatMessage(isMine: true, text: "كنت مشغولة، آسفة"),
        ChatMessage(isMine: false, text: "تمام. سوي اللي تبين.")
    ])
    .padding()
    .frame(maxHeight: .infinity)
    .background { AppBackground() }
    .environment(\.layoutDirection, .rightToLeft)
}
