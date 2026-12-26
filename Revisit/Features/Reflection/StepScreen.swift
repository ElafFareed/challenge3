import SwiftUI

/// الإطار المشترك للشاشات: زر الرجوع، شريط التقدّم، العنوان، والخلفية.
/// StepScreen("أين حدث الموقف؟", step: 1) { المحتوى } bottom: { الزر الثابت تحت }
struct StepScreen<Content: View, Bottom: View>: View {
    let title: LocalizedStringKey
    var step: Int?
    var choices: String? // السطر الأزرق فوق العنوان: اللي اختاره المستخدم قبل
    var titleStyle: AppTextStyle
    var onBack: (() -> Void)?
    var onDone: (() -> Void)?
    let content: Content
    let bottom: Bottom

    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    init(
        _ title: LocalizedStringKey,
        step: Int? = nil,
        choices: String? = nil,
        titleStyle: AppTextStyle = .screenTitle,
        onBack: (() -> Void)? = nil,
        onDone: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder bottom: () -> Bottom = { EmptyView() }
    ) {
        self.title = title
        self.step = step
        self.choices = choices
        self.titleStyle = titleStyle
        self.onBack = onBack
        self.onDone = onDone
        self.content = content()
        self.bottom = bottom()
    }

    var body: some View {
        // نعرف طول الشاشة، عشان الزر الأساسي يكون تحت دائمًا
        GeometryReader { screen in
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(spacing: 0) {
                        VStack(alignment: .leading, spacing: AppSpacing.l) {
                            header
                            // العنوان، ثم محتوى كل شاشة
                            VStack(alignment: .leading, spacing: 0) {
                                if let choices {
                                    Text(verbatim: choices)
                                        .appText(.custom(15, .medium, 26))
                                        .foregroundStyle(theme.link)
                                        .lineLimit(1) // إجابة مكتوبة طويلة تنتهي بـ …
                                }
                                Text(title).appText(titleStyle)
                            }
                            content
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true) // عشان ما ينضغط الكلام

                        Spacer(minLength: AppSpacing.l)
                        bottom
                    }
                    .foregroundStyle(theme.ink)
                    .padding(.horizontal, AppSpacing.screenSide)
                    .padding(.top, 12)
                    .frame(minHeight: screen.size.height)
                    .id("page")
                }
                // الكيبورد طلع: ننزل لآخر الصفحة عشان الكلام والزر يبانون
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                    withAnimation { scroll.scrollTo("page", anchor: .bottom) }
                }
            }
        }
        // مسافة تحت المحتوى، وفوق الكيبورد وقت الكتابة
        .safeAreaPadding(.bottom, 16)
        .scrollDismissesKeyboard(.interactively)
        .background { AppBackground() }
        .toolbar(.hidden, for: .navigationBar)
    }

    @ViewBuilder
    private var header: some View {
        // الصف العلوي: زر الرجوع، وزر ✓ إذا الشاشة تحتاجه
        HStack {
            CircleIconButton(icon: "chevron.backward", label: "رجوع") {
                if let onBack { onBack() } else { dismiss() }
            }
            Spacer()
            if let onDone {
                CircleIconButton(icon: "checkmark", label: "تم، العودة للرئيسية", action: onDone)
            }
        }
        // شريط التقدّم
        if let step {
            ProgressIndicator(current: step, total: 4)
        }
    }
}

/// عمودان متساويان لبطاقات الاختيار.
let twoColumns = Array(repeating: GridItem(spacing: AppSpacing.s), count: 2)
