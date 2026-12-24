import SwiftUI

/// الإطار المشترك للشاشات: زر الرجوع، شريط التقدّم، العنوان، والخلفية.
/// StepScreen("أين حدث الموقف؟", step: 1) { ... }
struct StepScreen<Content: View>: View {
    let title: LocalizedStringKey
    var step: Int?
    let content: Content

    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    init(_ title: LocalizedStringKey, step: Int? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.step = step
        self.content = content()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.l) {
                CircleIconButton(icon: "chevron.backward", label: "رجوع") { dismiss() }
                if let step {
                    ProgressIndicator(current: step, total: 4)
                }
                Text(title).appText(.screenTitle)
                content
            }
            .foregroundStyle(theme.ink)
            .padding(.horizontal, AppSpacing.screenSide)
            .padding(.top, 12)
            .padding(.bottom, 18)
        }
        .scrollDismissesKeyboard(.interactively)
        .background { AppBackground() }
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// عمودان متساويان لبطاقات الاختيار.
let twoColumns = Array(repeating: GridItem(spacing: AppSpacing.s), count: 2)
