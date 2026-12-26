import SwiftUI

struct WriteFreeView: View {
    @Environment(FreeWritingViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router
    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss
    @FocusState private var isWriting: Bool

    private var needsHelp: Bool { SafetyChecker.needsHelp(viewModel.text) }

    var body: some View {
        // نعرف طول الشاشة، عشان مربع الكتابة ياخذ المساحة الباقية
        GeometryReader { screen in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    CircleIconButton(icon: "chevron.backward", label: "رجوع") { dismiss() }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("اكتب ما حدث").appText(.largeTitle)
                        Text("اكتب بالترتيب الذي يناسبك. لا يلزم أن يكون مكتملًا.")
                            .appText(.bodySecondary)
                            .foregroundStyle(theme.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    if needsHelp {
                        SafetyCard().fixedSize(horizontal: false, vertical: true) // عشان ما ينقص نصها
                    }
                    writingCard
                    if !needsHelp { buttons }
                }
                .foregroundStyle(theme.ink)
                .padding(.horizontal, AppSpacing.screenSide)
                .padding(.top, 12)
                .frame(minHeight: screen.size.height)
            }
        }
        // مسافة تحت المحتوى، وفوق الكيبورد وقت الكتابة
        .safeAreaPadding(.bottom, 16)
        .scrollDismissesKeyboard(.interactively)
        .background { AppBackground() }
        .toolbar(.hidden, for: .navigationBar)
    }

    private var writingCard: some View {
        @Bindable var viewModel = viewModel

        return VStack(alignment: .leading, spacing: 0) {
            TextField("ماذا حدث؟", text: $viewModel.text, prompt: Text(verbatim: ""), axis: .vertical)
                .appText(.custom(19, .regular, 34))
                .fixedSize(horizontal: false, vertical: true) // النص الطويل يكبّر المربع وما ينقص
                .focused($isWriting)
                // نكتب التلميح بنفسنا عشان يطلع في نفس مكان الكلام
                .overlay(alignment: .topLeading) {
                    if viewModel.text.isEmpty {
                        Text("ماذا حدث؟")
                            .appText(.custom(19, .regular, 34))
                            .foregroundStyle(theme.hint)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            Spacer(minLength: AppSpacing.xs)
            HStack {
                Spacer()
                CircleIconButton(icon: "clipboard", label: "لصق", isLink: true, action: paste)
            }
            .padding(14)
        }
        .frame(minHeight: 150, maxHeight: .infinity)
        .background { OptionBackground(isSelected: false, radius: 32) }
        // الضغط في أي مكان من المربع يبدأ الكتابة
        .contentShape(.rect(cornerRadius: 32))
        .onTapGesture { isWriting = true }
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            PrimaryButton("استمرار") { router.push(.freeWritingAnalysis) }
            PrimaryButton("الحفظ، والعودة لاحقًا", kind: .glass) {
                // RootView يحفظ المسودة مع كل انتقال، وهنا نروح للسجل
                router.path = [.history]
            }
        }
        .disabled(!viewModel.canAnalyze)
    }

    // يضيف النص المنسوخ بعد الكلام المكتوب
    private func paste() {
        guard let pasted = UIPasteboard.general.string, !pasted.isEmpty else { return }
        viewModel.text += viewModel.text.isEmpty ? pasted : " " + pasted
    }
}

#Preview {
    NavigationStack { WriteFreeView() }
        .environment(AppRouter())
        .environment(FreeWritingViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
