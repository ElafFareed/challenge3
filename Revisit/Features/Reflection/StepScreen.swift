import SwiftUI

/// الإطار المشترك للشاشات: زر الرجوع، شريط التقدّم، العنوان، والخلفية.
/// StepScreen("أين حدث الموقف؟", step: 1) { ... }
struct StepScreen<Content: View>: View {
    let title: LocalizedStringKey
    var step: Int?
    var onDone: (() -> Void)?
    let content: Content
    
    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss
    
    init(_ title: LocalizedStringKey, step: Int? = nil, onDone: (() -> Void)? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.step = step
        self.onDone = onDone
        self.content = content()
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                // الصف العلوي: زر الرجوع، وزر ✓ إذا الشاشة تحتاجه
                HStack {
                    CircleIconButton(icon: "chevron.backward", label: "رجوع") { dismiss() }
                    Spacer()
                    if let onDone {
                        CircleIconButton(icon: "checkmark", label: "تم، العودة للرئيسية", action: onDone)
                    }
                }
                // شريط التقدّم
                if let step {
                    ProgressIndicator(current: step, total: 4)
                }
                // العنوان، ثم محتوى كل شاشة
                Text(title).appText(.screenTitle)
                content
            }
            .foregroundStyle(theme.ink)
            .padding(.horizontal, AppSpacing.screenSide)
            .padding(.top, 12)
            .padding(.bottom, 2)
        }
        // مسافة تحت المحتوى، وفوق الكيبورد وقت الكتابة
        .safeAreaPadding(.bottom, 16)
        .scrollDismissesKeyboard(.interactively)
        .background { AppBackground() }
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// عمودان متساويان لبطاقات الاختيار.
let twoColumns = Array(repeating: GridItem(spacing: AppSpacing.s), count: 2)
