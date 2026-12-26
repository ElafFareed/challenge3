import SwiftUI

struct HistoryView: View {
    @Environment(HistoryViewModel.self) private var viewModel
    @Environment(FreeWritingViewModel.self) private var freeWriting
    @Environment(AppRouter.self) private var router
    @Environment(\.appTheme) private var theme
    @Environment(\.dismiss) private var dismiss

    @State private var isSearching = false
    @FocusState private var searchIsFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            topBar
            Text("السجل").appText(.largeTitle).padding(.horizontal, AppSpacing.screenSide)
            if isSearching { searchField }
            filters
            if viewModel.hasError {
                Text("حدث خطأ في السجل. حاول مرة أخرى.")
                    .appText(.bodySecondary)
                    .foregroundStyle(theme.danger)
                    .padding(.horizontal, AppSpacing.screenSide)
            }
            if viewModel.visibleSessions.isEmpty {
                emptyMessage
            } else {
                list
            }
        }
        .foregroundStyle(theme.ink)
        .padding(.top, 12)
        .background { AppBackground() }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { viewModel.load() }
    }

    private var topBar: some View {
        HStack {
            CircleIconButton(icon: "chevron.backward", label: "رجوع") { dismiss() }
            Spacer()
            CircleIconButton(
                icon: isSearching ? "xmark" : "magnifyingglass",
                label: isSearching ? "إغلاق البحث" : "بحث"
            ) {
                isSearching.toggle()
                viewModel.searchText = ""
                searchIsFocused = isSearching
            }
        }
        .padding(.horizontal, AppSpacing.screenSide)
    }

    private var searchField: some View {
        @Bindable var viewModel = viewModel
        return TextField("ابحث في السجل", text: $viewModel.searchText)
            .appText(.body)
            .focused($searchIsFocused)
            .submitLabel(.search)
            .padding(.horizontal, AppSpacing.m)
            .frame(minHeight: 48)
            .background { OptionBackground(isSelected: false, radius: 24) }
            .padding(.horizontal, AppSpacing.screenSide)
    }

    // الكل، المسودات، المواقف، الرسائل، الكتابات
    private var filters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: AppSpacing.xs) {
                filterChip("الكل", kind: nil)
                ForEach(SessionKind.allCases, id: \.self) { kind in
                    filterChip(kind.filterTitle, kind: kind)
                }
            }
            .padding(.horizontal, AppSpacing.screenSide)
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .fixedSize(horizontal: false, vertical: true)
    }

    private func filterChip(_ title: LocalizedStringKey, kind: SessionKind?) -> some View {
        let isSelected = viewModel.filter == kind
        return Button { viewModel.filter = kind } label: {
            Text(title)
                .appText(.custom(15, isSelected ? .semiBold : .medium, 24))
                .padding(.horizontal, AppSpacing.m)
                .frame(minHeight: 44)
                .selectable(isSelected, radius: 22)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var emptyMessage: some View {
        Text(viewModel.sessions.isEmpty ? "ما تحلّله أو تكتبه سيظهر هنا." : "لا توجد سجلات هنا.")
            .appText(.body)
            .foregroundStyle(theme.muted)
            .multilineTextAlignment(.center)
            .padding(AppSpacing.xl)
            .frame(maxWidth: .infinity)
            .background { OptionBackground(isSelected: false, radius: 28) }
            .padding(.horizontal, AppSpacing.screenSide)
            .frame(maxHeight: .infinity, alignment: .top)
    }

    // List تعطينا السحب للحذف جاهز
    private var list: some View {
        List {
            Section {
                ForEach(viewModel.visibleSessions, id: \.id) { session in
                    Button { open(session) } label: { HistoryRow(session: session) }
                        .buttonStyle(.plain)
                        .swipeActions(edge: .trailing) {
                            Button("حذف", role: .destructive) { viewModel.delete(id: session.id) }
                                .tint(theme.danger)
                        }
                        .listRowBackground(theme.surface)
                        .listRowSeparatorTint(theme.separator)
                }
            }
            .listSectionMargins(.horizontal, AppSpacing.screenSide)
            .listSectionMargins(.top, 0)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.immediately)
    }

    // المسودة تنفتح للكتابة، والباقي ينفتح للقراءة
    private func open(_ session: ReflectionSession) {
        if session.kind == .draft {
            freeWriting.open(session)
            router.push(.writeFree)
        } else {
            router.push(.historyDetails(session.id))
        }
    }
}

private struct HistoryRow: View {
    let session: ReflectionSession
    @Environment(\.appTheme) private var theme

    var body: some View {
        HStack(spacing: AppSpacing.s) {
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: session.title)
                    .appText(.custom(17, .medium, 26))
                    .lineLimit(2)
                Text(session.kind.title)
                    .appText(.caption)
                    .foregroundStyle(theme.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(verbatim: HistoryViewModel.dateText(session.date))
                .appText(.caption)
                .foregroundStyle(theme.muted)
                .fixedSize()
            Image(systemName: "chevron.forward")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(theme.muted)
                .accessibilityHidden(true)
        }
        .foregroundStyle(theme.ink)
        .frame(minHeight: 52)
        .contentShape(.rect)
    }
}

#Preview {
    let repository = ReflectionRepository(controller: PersistenceController(inMemory: true))
    let _ = try? repository.save(
        id: UUID(), kind: .situation, text: "تغيّرت الخطة فجأة", context: "العمل · المشرف", readings: ["قراءة"]
    )
    NavigationStack { HistoryView() }
        .environment(HistoryViewModel(repository: repository))
        .environment(FreeWritingViewModel())
        .environment(AppRouter())
        .environment(\.layoutDirection, .rightToLeft)
}
