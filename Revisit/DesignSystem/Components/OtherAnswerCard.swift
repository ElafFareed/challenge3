import SwiftUI

/// خيار «أكتب إجابة أخرى»: مربع متقطّع، ولما ينضغط يتحوّل لخانة كتابة.
struct OtherAnswerCard: View {
    @Binding var text: String
    let isSelected: Bool
    let action: () -> Void

    @Environment(\.appTheme) private var theme
    @FocusState private var isWriting: Bool

    private let title: LocalizedStringKey = "أكتب إجابة أخرى"

    var body: some View {
        Group {
            if isSelected { field } else { button }
        }
        // ينفتح الكيبورد أول ما ينختار
        .onChange(of: isSelected) { isWriting = isSelected }
    }

    private var button: some View {
        Button(action: action) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "pencil")
                    .accessibilityHidden(true)
                // إذا كتب شي قبل، يبقى ظاهر
                Text(text.isEmpty ? title : "\(text)")
                    .appText(.custom(16, .regular, 26))
                    .lineLimit(2)
            }
            .foregroundStyle(theme.muted)
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 56)
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .strokeBorder(theme.hint.opacity(0.7), style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
            }
            .contentShape(.rect(cornerRadius: 22))
        }
        .buttonStyle(.plain)
    }

    private var field: some View {
        HStack(spacing: AppSpacing.s) {
            Image(systemName: "pencil")
                .font(.system(size: 15))
                .foregroundStyle(theme.link)
                .frame(width: 32, height: 32)
                .background(theme.iconTile, in: .rect(cornerRadius: 11))
                .accessibilityHidden(true)
            TextField(title, text: $text, axis: .vertical)
                .appText(.custom(16, .semiBold, 26))
                .foregroundStyle(theme.ink)
                .lineLimit(1...4)
                .offset(y: 3) // TextField يزيد مسافة تحت الكلام، فننزّله للنص
                .focused($isWriting)
                .submitLabel(.done)
                .onChange(of: text) {
                    // زر «تم» في الكيبورد يقفل الكتابة بدل ما ينزل سطر
                    if text.contains("\n") {
                        text = text.replacingOccurrences(of: "\n", with: "")
                        isWriting = false
                    }
                }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity, minHeight: 56)
        .selectable(true, radius: 22)
        .onTapGesture { isWriting = true }
        .accessibilityAddTraits(.isSelected)
    }
}

#Preview {
    @Previewable @State var text = ""
    @Previewable @State var isSelected = false

    OtherAnswerCard(text: $text, isSelected: isSelected) { isSelected = true }
        .padding()
        .background { AppBackground() }
        .environment(\.layoutDirection, .rightToLeft)
}
