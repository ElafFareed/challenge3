import SwiftUI

@main
struct RevisitApp: App {
    @AppStorage("appTheme") private var theme = AppTheme.calm
    @AppStorage("textSize") private var textSize = AppTextSize.normal
    @AppStorage("reduceMotion") private var reduceMotion = false
    @AppStorage("widerSpacing") private var widerSpacing = false
    @AppStorage(AppLanguage.storageKey) private var language = AppLanguage.phone

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.appTheme, theme)
                .environment(\.appTextScale, textSize.scale)
                .environment(\.appWiderSpacing, widerSpacing)
                .environment(\.appReduceMotion, reduceMotion)
                .environment(\.layoutDirection, language.layoutDirection)
                .environment(\.locale, language.locale)
                .preferredColorScheme(theme.colorScheme)
        }
    }
}
