import SwiftUI

struct FreeWritingAnalysisView: View {
    @Environment(FreeWritingViewModel.self) private var viewModel
    @Environment(AppRouter.self) private var router
    @Environment(\.appTheme) private var theme

    @State private var showsIdeas = false

    var body: some View {
        StepScreen("تحليل الموقف", onDone: { router.popToRoot() }) {
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                Text("قراءة مقترحة للتحقق منها، وليست الإجابة الصحيحة.")
                    .appText(.bodySecondary)
                    .foregroundStyle(theme.muted)
                editLink
            }
            analysisCard
            if viewModel.reading != nil {
                if showsIdeas {
                    ideasCard
                } else {
                    PrimaryButton("اقتراح حلول", icon: "sparkle") {
                        showsIdeas = true
                        // تكمل حتى لو ضغط «إخفاء»، وتكون جاهزة إذا رجع
                        Task { await viewModel.loadIdeas() }
                    }
                }
            }
        }
        .task { await viewModel.analyze() }
    }

    private var editLink: some View {
        Button { router.pop() } label: {
            HStack(spacing: 6) {
                Image(systemName: "pencil").font(.system(size: 14))
                Text("العودة لتعديل ما كتبته").underline().appText(.custom(14, .regular, 24))
            }
            .foregroundStyle(theme.muted)
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    // MARK: - القراءة والمشاعر

    private var analysisCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            HStack {
                Text("ما فهمناه مما كتبت")
                    .appText(.custom(14, .medium, 25))
                    .foregroundStyle(theme.muted)
                Spacer()
                if viewModel.readings.count > 1 { nextReadingButton }
            }
            .frame(minHeight: 36)

            if viewModel.isLoading {
                ProgressView("نحلّل الموقف… قد يستغرق هذا نصف دقيقة.")
                    .appText(.bodySecondary)
                    .frame(maxWidth: .infinity, minHeight: 160)
            } else if let error = viewModel.errorMessage {
                Text(error).appText(.body).foregroundStyle(theme.danger)
                PrimaryButton("حاول مرة أخرى", icon: "arrow.clockwise", kind: .secondary) {
                    Task { await viewModel.analyze() }
                }
            } else if let reading = viewModel.reading {
                Text(verbatim: reading)
                    .appText(.bodyLarge)
                    .frame(minHeight: 93, alignment: .top)
                if !viewModel.emotions.isEmpty { emotionsRow }
            } else if let notice = viewModel.notice {
                Text(verbatim: notice).appText(.bodyLarge)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { OptionBackground(isSelected: false, radius: 30) }
    }

    private var nextReadingButton: some View {
        Button { viewModel.showNextReading() } label: {
            HStack(spacing: 6) {
                Image(systemName: "arrow.triangle.2.circlepath").font(.system(size: 13))
                Text("قراءة أخرى · \(viewModel.readingIndex + 1)/\(viewModel.readings.count)")
                    .appText(.custom(14, .medium, 24))
            }
            .foregroundStyle(theme.link)
            .padding(.horizontal, 14)
            .frame(minHeight: 36)
            .background(theme.surface, in: .capsule)
            .contentShape(.rect.inset(by: -4)) // مساحة ضغط ٤٤
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var emotionsRow: some View {
        Divider().overlay(theme.separator)
        Text("مشاعر محتملة").appText(.custom(16, .semiBold, 27))
        // جنب بعض، وإذا الخط كبير تصير تحت بعض
        ViewThatFits(in: .horizontal) {
            HStack(spacing: AppSpacing.xxl) {
                ForEach(chips, id: \.name) { chip in
                    EmotionChip(title: LocalizedStringKey(chip.name), color: chip.color)
                        .fixedSize()
                        // ثلاثة مشاعر تتوزع على عرض البطاقة، والأقل تبدأ من اليمين
                        .frame(maxWidth: chips.count == 3 ? .infinity : nil)
                }
            }
            VStack(alignment: .leading, spacing: AppSpacing.xs) {
                ForEach(chips, id: \.name) { chip in
                    EmotionChip(title: LocalizedStringKey(chip.name), color: chip.color)
                }
            }
        }
    }

    // لون النقطة حسب ترتيب الشعور: أزرق، بنفسجي، وردي
    private var chips: [(name: String, color: Color)] {
        Array(zip(viewModel.emotions, [theme.confusion, theme.embarrassment, theme.pressure]))
            .map { (name: $0.0, color: $0.1) }
    }

    // MARK: - الأفكار

    private var ideasCard: some View {
        VStack(alignment: .leading, spacing: AppSpacing.xs) {
            HStack {
                Text("أفكار يمكنك تجربتها").appText(.custom(15, .bold, 26))
                Spacer()
                Button("إخفاء") { showsIdeas = false }
                    .appText(.custom(14, .regular, 24))
                    .foregroundStyle(theme.link)
                    .buttonStyle(.plain)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
            }
            if let error = viewModel.ideasError {
                Text(error).appText(.bodySecondary).foregroundStyle(theme.danger)
                PrimaryButton("حاول مرة أخرى", kind: .secondary) {
                    Task { await viewModel.loadIdeas() }
                }
            } else if viewModel.ideas.isEmpty {
                ProgressView("نفكّر في حلول…")
                    .appText(.bodySecondary)
                    .frame(maxWidth: .infinity, minHeight: 100)
            } else {
                ForEach(viewModel.ideas, id: \.self) { idea in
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

#Preview {
    let viewModel = FreeWritingViewModel()
    let _ = viewModel.text = "تغيّرت الخطة فجأة في الاجتماع"
    NavigationStack { FreeWritingAnalysisView() }
        .environment(AppRouter())
        .environment(viewModel)
        .environment(\.layoutDirection, .rightToLeft)
}
