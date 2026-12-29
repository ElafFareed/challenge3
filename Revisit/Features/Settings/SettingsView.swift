import SwiftUI

/// يربط صفحة المظهر بحذف السجلات.
struct SettingsScreen: View {
    @Environment(HistoryViewModel.self) private var history

    var body: some View {
        SettingsView(onDeleteAll: { try history.deleteAll() })
    }
}

struct SettingsView: View {
    // تنحفظ في الجهاز لحالها، وتبقى بعد إغلاق التطبيق.
    @AppStorage("appTheme") private var theme = AppTheme.calm
    @AppStorage("textSize") private var textSize = AppTextSize.normal
    @AppStorage("reduceMotion") private var reduceMotion = false
    @AppStorage("widerSpacing") private var widerSpacing = false
    @AppStorage(AppLanguage.storageKey) private var language = AppLanguage.phone

    // تجي من SettingsScreen. في المعاينة بدون ربط، فتظهر رسالة «تعذّر الحذف».
    var onDeleteAll: @MainActor () async throws -> Void = { throw CancellationError() }

    @Environment(\.dismiss) private var dismiss
    @State private var isConfirming = false
    @State private var deleteMessage: LocalizedStringKey?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                CircleIconButton(icon: "chevron.backward", label: "رجوع") { dismiss() }
                Text("المظهر").appText(.largeTitle)
                languageCard
                themeCard
                textSizeCard
                readingCard
                privacyCard
            }
            .foregroundStyle(theme.ink)
            .padding(.horizontal, AppSpacing.screenSide)
            .padding(.top, 12)
            .padding(.bottom, 18)
        }
        .background { AppBackground() }
        .toolbar(.hidden, for: .navigationBar)
        // عشان يبان التغيير في نفس الصفحة مباشرة.
        .environment(\.appTheme, theme)
        .environment(\.appTextScale, textSize.scale)
        .environment(\.appWiderSpacing, widerSpacing)
    }

    private var languageCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("اللغة").appText(.button)
            HStack(spacing: 8) {
                ForEach(AppLanguage.allCases, id: \.self) { option in
                    SelectionCard("\(option.name)", isSelected: language == option) {
                        language = option
                    }
                }
            }
        }
        .appCard()
    }

    private var themeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("النمط").appText(.button)
            HStack(spacing: 8) {
                ForEach(AppTheme.allCases, id: \.self) { option in
                    Button { theme = option } label: {
                        VStack(spacing: 4) {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(option.background)
                                .frame(height: 64)
                            Text(option.title).appText(.custom(15, .semiBold, 24))
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, minHeight: 116)
                        .selectable(theme == option, radius: 20)
                    }
                    .accessibilityAddTraits(theme == option ? .isSelected : [])
                }
            }
            .buttonStyle(ChoiceButtonStyle())
        }
        .appCard()
    }

    private var textSizeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("حجم الخط").appText(.button)
            HStack(spacing: 8) {
                ForEach(AppTextSize.allCases, id: \.self) { option in
                    SelectionCard(option.title, isSelected: textSize == option) {
                        textSize = option
                    }
                }
            }
        }
        .appCard()
    }

    private var readingCard: some View {
        VStack(spacing: 8) {
            Toggle(isOn: $reduceMotion) {
                rowText("تقليل الحركة", "بدون انتقالات متحركة")
            }
            Divider()
            Toggle(isOn: $widerSpacing) {
                rowText("تباعد أوسع بين السطور", "لقراءة أسهل")
            }
        }
        .tint(theme.primary)
        .appCard()
    }

    private var privacyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("الخصوصية").appText(.button)
            if isConfirming {
                Text("هل تريد حذف كل السجلات نهائيًا؟ لا يمكن التراجع عن ذلك.").appText(.body)
                HStack(spacing: 12) {
                    PrimaryButton("تأكيد الحذف", kind: .danger, action: deleteAll)
                    PrimaryButton("إلغاء", kind: .secondary) { isConfirming = false }
                }
            } else {
                HStack {
                    rowText("حذف كل السجلات", "يحذف كل ما كتبته نهائيًا")
                    Spacer()
                    Button("حذف", role: .destructive) { isConfirming = true }
                        .buttonStyle(.glass)
                        .tint(theme.danger)
                }
            }
            if let deleteMessage {
                Text(deleteMessage).appText(.bodySecondary).foregroundStyle(theme.link)
            }
        }
        .appCard()
    }

    private func rowText(_ title: LocalizedStringKey, _ details: LocalizedStringKey) -> some View {
        VStack(alignment: .leading) {
            Text(title).appText(.button)
            Text(details).appText(.caption).foregroundStyle(theme.muted)
        }
    }

    private func deleteAll() {
        isConfirming = false
        Task {
            do {
                try await onDeleteAll()
                deleteMessage = "تم حذف كل السجلات."
            } catch {
                deleteMessage = "تعذّر حذف السجلات. حاول مرة أخرى."
            }
        }
    }
}

// الصفحة تقرأ النمط من @AppStorage، فكل معاينة لها مخزن خاص.
#Preview("هادئ") {
    let store = UserDefaults(suiteName: "preview-settings-calm")!
    let _ = store.set(AppTheme.calm.rawValue, forKey: "appTheme")
    SettingsView()
        .defaultAppStorage(store)
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("جليدي") {
    let store = UserDefaults(suiteName: "preview-settings-ice")!
    let _ = store.set(AppTheme.ice.rawValue, forKey: "appTheme")
    SettingsView()
        .defaultAppStorage(store)
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("ليلي") {
    let store = UserDefaults(suiteName: "preview-settings-night")!
    let _ = store.set(AppTheme.night.rawValue, forKey: "appTheme")
    SettingsView()
        .defaultAppStorage(store)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
