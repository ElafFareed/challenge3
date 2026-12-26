import SwiftUI

enum ReplyTone: CaseIterable {
    case polite, professional, friendly, direct, firm, angry

    var title: LocalizedStringKey {
        switch self {
        case .polite: "مهذب"
        case .professional: "احترافي"
        case .friendly: "ودّي"
        case .direct: "مباشر"
        case .firm: "حازم"
        case .angry: "غاضب"
        }
    }
}

/// الخطوات: كتابة الرسالة ← انتظار ← قراءات محتملة ← رد مقترح.
struct MessageView: View {
    // نهى تربطها بـ MessageAnalysisViewModel.
    var analyze: @MainActor (String) async throws -> [String] = { _ in [] }
    var suggestReply: @MainActor (String, ReplyTone) async throws -> String = { _, _ in "" }

    enum Step { case input, loading, analysis, reply }

    @State private var step = Step.input
    @State private var message = ""
    @State private var readings: [String] = []
    @State private var index = 0
    @State private var hasError = false
    @FocusState private var isWriting: Bool
    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    private var needsHelp: Bool { SafetyChecker.needsHelp(message) }
    private var isEmpty: Bool { message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    var body: some View {
        // نعرف طول الشاشة، عشان الزر الأساسي يكون تحت دائمًا
        GeometryReader { screen in
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        HStack {
                            CircleIconButton(icon: "chevron.backward", label: "رجوع", action: goBack)
                            Spacer()
                            if step == .analysis || step == .reply {
                                CircleIconButton(icon: "checkmark", label: "تم، العودة للرئيسية") { dismiss() }
                            }
                        }
                        Text("رسالة أريد فهمها").appText(.screenTitle)

                        switch step {
                        case .input: inputStep
                        case .loading: loadingStep
                        case .analysis: analysisStep
                        case .reply:
                            messageCard
                            ReplySection(message: message, suggestReply: suggestReply) {
                                // الكيبورد طلع: ننزل لآخر الصفحة عشان النص وزر الحفظ يبانون
                                withAnimation { scroll.scrollTo("reply", anchor: .bottom) }
                            }
                            .id("reply")
                            Spacer(minLength: 0)
                        }
                    }
                    .foregroundStyle(theme.ink)
                    .padding(.horizontal, AppSpacing.screenSide)
                    .padding(.top, 12)
                    .frame(minHeight: screen.size.height)
                }
            }
        }
        // مسافة تحت المحتوى، وفوق الكيبورد وقت الكتابة
        .safeAreaPadding(.bottom, 16)
        .scrollDismissesKeyboard(.interactively)
        .background { AppBackground() }
        .toolbar(.hidden, for: .navigationBar)
    }

    // ١. كتابة الرسالة
    @ViewBuilder
    private var inputStep: some View {
        if needsHelp {
            SafetyCard().fixedSize(horizontal: false, vertical: true) // عشان ما ينقص نصها
        }

        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Text("الصق الرسالة أو اكتبها").appText(.bodyLarge)
            inputCard
            sampleButton
            if hasError {
                Text("تعذّرت قراءة الرسالة. حاول مرة أخرى.")
                    .appText(.bodySecondary)
                    .foregroundStyle(theme.danger)
            }
        }

        Spacer(minLength: 0)

        if !needsHelp {
            PrimaryButton("اقرأ الرسالة", kind: isEmpty ? .dashed : .primary) { step = .loading }
                .disabled(isEmpty)
        }
    }

    private var inputCard: some View {
        ZStack(alignment: .topLeading) {
            // مقاس المربع: يصغر مع الكيبورد، ويكبر لو الرسالة أطول منه
            Color.clear.frame(minHeight: 150, maxHeight: 228)

            TextField("الصق الرسالة أو اكتبها", text: $message, prompt: Text(verbatim: ""), axis: .vertical)
                .appText(.custom(17, .regular, 29))
                .fixedSize(horizontal: false, vertical: true)
                .focused($isWriting)
                // نكتب التلميح بنفسنا عشان يطلع في نفس مكان الكلام
                .overlay(alignment: .topLeading) {
                    if message.isEmpty {
                        Text("مثال: ما وصلك من شخص ولم تفهم قصده")
                            .appText(.custom(17, .regular, 29))
                            .foregroundStyle(theme.hint)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 16)
                .padding(.bottom, 66) // مكان زر اللصق
        }
        .overlay(alignment: .bottomTrailing) {
            CircleIconButton(icon: "clipboard", label: "لصق", isLink: true) {
                if let text = UIPasteboard.general.string, !text.isEmpty { message = text }
            }
            .padding(14)
        }
        .background { OptionBackground(isSelected: false, radius: 28) }
        // الضغط في أي مكان من المربع يبدأ الكتابة
        .contentShape(.rect(cornerRadius: 28))
        .onTapGesture { isWriting = true }
    }

    private var sampleButton: some View {
        Button {
            message = "العرض كان حلو، بس خلّينا نتكلم بكرة عن بعض النقاط."
            isWriting = false
        } label: {
            Text("استخدم رسالة تجريبية")
                .appText(.bodySecondary)
                .foregroundStyle(theme.link)
                .padding(.horizontal, AppSpacing.m)
                .frame(minHeight: 44)
                .background { DashedBackground() }
                .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }

    // ٢. الانتظار. إذا رجع المستخدم، يتوقف الطلب لحاله.
    private var loadingStep: some View {
        VStack(spacing: 10) {
            Spacer()
            Text("أقرأ الرسالة…").appText(.custom(24, .bold, 36))
            Text("هذا يستغرق لحظات. لن يتغير شيء على الشاشة.")
                .appText(.bodySecondary)
                .foregroundStyle(theme.muted)
            Spacer()
            PrimaryButton("إلغاء", kind: .glass) { step = .input }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .task { await readMessage() }
    }

    // ٣. القراءات المحتملة
    @ViewBuilder
    private var analysisStep: some View {
        messageCard

        VStack(alignment: .leading, spacing: AppSpacing.s) {
            HStack {
                Text("تحليلات محتملة")
                Spacer()
                Text("القراءة \(index + 1) من \(readings.count)")
            }
            .appText(.custom(13, .regular, 22))
            .foregroundStyle(theme.muted)

            Text(readings[index])
                .appText(.custom(21, .semiBold, 36))
                .frame(minHeight: 108, alignment: .top)

            if readings.count > 1 {
                PrimaryButton("قراءة أخرى", icon: "arrow.triangle.2.circlepath", kind: .selected) {
                    index = (index + 1) % readings.count
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .background { OptionBackground(isSelected: false, radius: 30) }

        Spacer(minLength: 0)

        PrimaryButton("اقتراح رد") { step = .reply }
    }

    // الرسالة الأصلية، بشكل فقاعة محادثة
    private var messageCard: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("الرسالة")
                .appText(.custom(13, .semiBold, 22))
                .foregroundStyle(theme.muted)
            Text(message).appText(.custom(17, .regular, 27))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .background { OptionBackground(isSelected: false, radius: 30, tailRadius: 8) }
    }

    private func goBack() {
        switch step {
        case .input: dismiss()
        case .loading, .analysis: step = .input
        case .reply: step = .analysis
        }
    }

    private func readMessage() async {
        hasError = false
        do {
            let result = try await analyze(message)
            if Task.isCancelled { return }
            readings = result
            index = 0
            hasError = result.isEmpty
            step = result.isEmpty ? .input : .analysis
        } catch {
            if Task.isCancelled { return }
            hasError = true
            step = .input
        }
    }
}

// ٤. الرد المقترح
private struct ReplySection: View {
    let message: String
    let suggestReply: @MainActor (String, ReplyTone) async throws -> String
    let onKeyboard: () -> Void

    @State private var tone = ReplyTone.polite
    @State private var attempt = 0
    @State private var reply = ""
    @State private var draft = ""
    @State private var isEditing = false
    @State private var isEdited = false
    @State private var isCopied = false
    @FocusState private var isWriting: Bool
    @State private var hasError = false
    @Environment(\.appTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.s) {
            Text("اختر نبرة الرد").appText(.cardTitle)

            LazyVGrid(columns: Array(repeating: GridItem(spacing: 10), count: 3), spacing: 10) {
                ForEach(ReplyTone.allCases, id: \.self) { option in
                    SelectionCard(option.title, size: .tone, isSelected: tone == option) {
                        isEditing = false
                        tone = option
                    }
                }
            }

            replyCard

            if isEditing {
                PrimaryButton("إلغاء التعديل") { isEditing = false }
            } else {
                PrimaryButton(isCopied ? "تم النسخ" : "نسخ الرد", icon: "square.on.square") {
                    UIPasteboard.general.string = reply
                    isCopied = true
                }
                .disabled(reply.isEmpty)
            }
        }
        // يطلب ردًا جديدًا كل ما تغيرت النبرة أو انضغط «إعادة صياغة».
        .task(id: "\(tone)-\(attempt)") { await loadReply() }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
            onKeyboard()
        }
    }

    private var replyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(cardTitle)
                .appText(.bodySecondary)
                .foregroundStyle(theme.muted)

            if isEditing {
                TextField("تعديل الرد", text: $draft, axis: .vertical)
                    .appText(.custom(17, .medium, 30))
                    .focused($isWriting)
                Spacer(minLength: 0)
                PrimaryButton("حفظ التعديل", kind: .tile) {
                    reply = draft
                    isCopied = false
                    isEdited = true
                    isEditing = false
                }
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            } else if hasError {
                Text("تعذّر اقتراح رد.").appText(.bodySecondary).foregroundStyle(theme.danger)
                Spacer(minLength: 0)
                PrimaryButton("حاول مرة أخرى", kind: .tile) { attempt += 1 }
            } else if reply.isEmpty {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Text(reply).appText(.custom(17, .medium, 30))
                Spacer(minLength: 0)
                if tone == .angry { angryNote }
                HStack(spacing: 12) {
                    PrimaryButton("إعادة صياغة", kind: .tile) { attempt += 1 }
                    PrimaryButton("تعديل الرد", kind: .tile) {
                        draft = reply
                        isEditing = true
                        isWriting = true
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 221, alignment: .topLeading)
        .fixedSize(horizontal: false, vertical: true)
        .background { OptionBackground(isSelected: false, radius: 30) }
        .padding(.bottom, 4)
    }

    private var cardTitle: LocalizedStringKey {
        if isEditing { return "تعديل الرد" }
        return isEdited ? "الرد بعد التعديل" : "رد مقترح"
    }

    private var angryNote: some View {
        Text("نبرة قوية قد تُفهم بشكل سيئ. راجعها قبل أن ترسلها.")
            .appText(.custom(13, .regular, 21))
            .foregroundStyle(theme.muted)
            .padding(.horizontal, AppSpacing.s)
            .padding(.vertical, AppSpacing.xs)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.surface, in: .rect(cornerRadius: 14))
    }

    private func loadReply() async {
        reply = ""
        isCopied = false
        isEdited = false
        hasError = false
        do {
            let result = try await suggestReply(message, tone)
            if !Task.isCancelled { reply = result }
        } catch {
            if !Task.isCancelled { hasError = true }
        }
    }
}

// بيانات وهمية للمعاينة فقط.
#Preview("هادئ") {
    MessageView(
        analyze: { _ in
            try await Task.sleep(for: .seconds(1))
            return [
                "سارة راضية عن العرض بشكل عام، وتريد تعديلات صغيرة قبل اعتماده.",
                "سارة تريد مناقشة نقاط محددة، وهذا لا يعني أن العرض سيئ.",
                "ربما تؤجل سارة الحديث لأنها مشغولة اليوم، وليس لأنها غير راضية."
            ]
        },
        suggestReply: { _, _ in
            "شكرًا لك يا سارة على رأيك. يسعدني أن نتحدث غدًا، فما الوقت المناسب لك؟"
        }
    )
    .environment(\.layoutDirection, .rightToLeft)
}

#Preview("جليدي") {
    MessageView()
        .environment(\.appTheme, .ice)
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("ليلي") {
    MessageView()
        .environment(\.appTheme, .night)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
