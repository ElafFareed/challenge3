import SwiftUI

/// لغة التطبيق. أول مرة تكون لغة الجوال، وبعدها اللي يختاره المستخدم من الإعدادات.
enum AppLanguage: String, CaseIterable, Sendable {
    case arabic = "ar"
    case english = "en"

    static let storageKey = "appLanguage"

    /// لغة الجوال: العربي إذا كان عربي، والإنجليزي لأي لغة ثانية.
    static var phone: AppLanguage {
        Locale.preferredLanguages.first?.hasPrefix("ar") == true ? .arabic : .english
    }

    /// اللغة الحالية، للكود اللي خارج الشاشات.
    static var current: AppLanguage {
        UserDefaults.standard.string(forKey: storageKey).flatMap(AppLanguage.init) ?? phone
    }

    /// لغة كلام مكتوب: أي حرف عربي فيه يعني أنه عربي.
    static func of(_ text: String) -> AppLanguage {
        if text.contains(where: { ("\u{0600}"..."\u{06FF}").contains($0) }) { return .arabic }
        return text.contains(where: \.isLetter) ? .english : current
    }

    // كل لغة تنكتب باسمها، عشان يلقاها اللي ما يقرأ الثانية
    var name: String { self == .arabic ? "العربية" : "English" }

    var locale: Locale { Locale(identifier: rawValue) }

    var layoutDirection: LayoutDirection { self == .arabic ? .rightToLeft : .leftToRight }

    /// ترجمة نص من Localizable، للكلام اللي نحفظه أو نرسله للـ AI.
    /// داخل الشاشات نكتب Text("...") عادي، وهو يترجم لحاله.
    func text(_ key: String) -> String {
        guard self == .english,
              let path = Bundle.main.path(forResource: rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path)
        else { return key } // النصوص الأصلية مكتوبة بالعربي
        return bundle.localizedString(forKey: key, value: key, table: nil)
    }

    /// يجمع الكلمات بفاصلة اللغة: «أ، ب» أو "a, b".
    func list(_ words: [String]) -> String {
        words.joined(separator: self == .arabic ? "، " : ", ")
    }
}
