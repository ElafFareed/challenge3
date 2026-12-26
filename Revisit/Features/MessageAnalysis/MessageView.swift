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
    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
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
                    ReplySection(message: message, suggestReply: suggestReply)
                }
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

    // ١. كتابة الرسالة
    @ViewBuilder
    private var inputStep: some View {
        Text("الصق الرسالة أو اكتبها").appText(.bodyLarge)

        if SafetyChecker.needsHelp(message) {
            SafetyCard()
        }

        VStack(alignment: .trailing) {
            TextField("مثال: ما وصلك من شخص ولم تفهم قصده", text: $message, axis: .vertical)
                .appText(.body)
                .frame(minHeight: 100, alignment: .top)
            CircleIconButton(icon: "doc.on.clipboard", label: "لصق") {
                if let text = UIPasteboard.general.string { message = text }
            }
        }
        .appCard(radius: 22)

        if hasError {
            Text("تعذّرت قراءة الرسالة. حاول مرة أخرى.")
                .appText(.bodySecondary)
                .foregroundStyle(theme.danger)
        }

        if !SafetyChecker.needsHelp(message) {
            PrimaryButton("اقرأ الرسالة") { step = .loading }
                .disabled(message.isEmpty)
        }
    }

    // ٢. الانتظار. إذا رجع المستخدم، يتوقف الطلب لحاله.
    private var loadingStep: some View {
        VStack(spacing: 8) {
            Text("أقرأ الرسالة…").appText(.custom(24, .bold, 36))
            Text("هذا يستغرق لحظات. لن يتغير شيء على الشاشة.")
                .appText(.bodySecondary)
                .foregroundStyle(theme.muted)
                .padding(.bottom, 40)
            PrimaryButton("إلغاء", kind: .secondary) { step = .input }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity, minHeight: 400)
        .task { await readMessage() }
    }

    // ٣. القراءات المحتملة
    @ViewBuilder
    private var analysisStep: some View {
        messageCard

        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("تحليلات محتملة")
                Spacer()
                Text("القراءة \(index + 1) من \(readings.count)")
            }
            .appText(.caption)
            .foregroundStyle(theme.muted)

            Text(readings[index]).appText(.custom(21, .semiBold, 36))

            PrimaryButton("قراءة أخرى", icon: "arrow.clockwise", kind: .secondary) {
                index = (index + 1) % readings.count
            }
        }
        .appCard()

        PrimaryButton("اقتراح رد") { step = .reply }
    }

    private var messageCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("الرسالة")
                .appText(.custom(13, .semiBold, 22))
                .foregroundStyle(theme.muted)
            Text(message).appText(.custom(17, .regular, 28))
        }
        .appCard()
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

    @State private var tone = ReplyTone.polite
    @State private var attempt = 0
    @State private var reply = ""
    @State private var draft = ""
    @State private var isEditing = false
    @State private var isCopied = false
    @State private var hasError = false
    @Environment(\.appTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("اختر نبرة الرد").appText(.cardTitle)

            LazyVGrid(columns: Array(repeating: GridItem(spacing: 10), count: 3), spacing: 10) {
                ForEach(ReplyTone.allCases, id: \.self) { option in
                    SelectionCard(option.title, size: .tone, isSelected: tone == option) {
                        tone = option
                    }
                }
            }
            .disabled(isEditing)

            if tone == .angry {
                Label("نبرة قوية قد تُفهم بشكل سيئ. راجعها قبل أن ترسلها.", systemImage: "exclamationmark.triangle")
                    .appText(.helper)
                    .foregroundStyle(theme.warning)
            }

            replyCard

            if isEditing {
                PrimaryButton("إلغاء التعديل") { isEditing = false }
            } else {
                PrimaryButton(isCopied ? "تم النسخ" : "نسخ الرد", icon: "doc.on.doc") {
                    UIPasteboard.general.string = reply
                    isCopied = true
                }
                .disabled(reply.isEmpty)
            }
        }
        // يطلب ردًا جديدًا كل ما تغيرت النبرة أو انضغط «إعادة صياغة».
        .task(id: "\(tone)-\(attempt)") { await loadReply() }
    }

    private var replyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(isEditing ? "تعديل الرد" : "رد مقترح")
                .appText(.bodySecondary)
                .foregroundStyle(theme.muted)

            if isEditing {
                TextField("تعديل الرد", text: $draft, axis: .vertical)
                    .appText(.custom(17, .medium, 30))
                PrimaryButton("حفظ التعديل", kind: .secondary) {
                    reply = draft
                    isCopied = false
                    isEditing = false
                }
                .disabled(draft.isEmpty)
            } else if hasError {
                Text("تعذّر اقتراح رد.").appText(.bodySecondary).foregroundStyle(theme.danger)
                PrimaryButton("حاول مرة أخرى", kind: .secondary) { attempt += 1 }
            } else if reply.isEmpty {
                ProgressView().frame(maxWidth: .infinity, minHeight: 100)
            } else {
                Text(reply).appText(.custom(17, .medium, 30))
                HStack(spacing: 12) {
                    PrimaryButton("إعادة صياغة", kind: .secondary) { attempt += 1 }
                    PrimaryButton("تعديل الرد", kind: .secondary) {
                        draft = reply
                        isEditing = true
                    }
                }
            }
        }
        .appCard()
    }

    private func loadReply() async {
        reply = ""
        isCopied = false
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
