import SwiftUI

/// العربي بخط Noto Sans Arabic، والإنجليزي بخط النظام SF Pro.
enum AppFontWeight: String {
    case regular = "NotoSansArabic-Regular"
    case medium = "NotoSansArabic-Medium"
    case semiBold = "NotoSansArabic-SemiBold"
    case bold = "NotoSansArabic-Bold"

    /// نفس الوزن في خط النظام
    var system: Font.Weight {
        switch self {
        case .regular: .regular
        case .medium: .medium
        case .semiBold: .semibold
        case .bold: .bold
        }
    }
}

/// أنماط النصوص: الحجم، الوزن، ارتفاع السطر.
struct AppTextStyle {
    let size: Double
    let weight: AppFontWeight
    let lineHeight: Double

    static let largeTitle = custom(34, .bold, 48)
    static let screenTitle = custom(30, .bold, 44)
    static let sectionTitle = custom(20, .semiBold, 32)
    static let cardTitle = custom(18, .semiBold, 28)
    static let bodyLarge = custom(18, .regular, 31)
    static let body = custom(16, .regular, 28)
    static let bodySecondary = custom(15, .regular, 26)
    static let button = custom(17, .semiBold, 26)
    static let option = custom(16, .medium, 26)
    static let caption = custom(13, .regular, 22)

    /// لمقاس يخص شاشة وحدة.
    static func custom(_ size: Double, _ weight: AppFontWeight, _ lineHeight: Double) -> AppTextStyle {
        AppTextStyle(size: size, weight: weight, lineHeight: lineHeight)
    }
}

/// حجم الخط من صفحة المظهر.
enum AppTextSize: String, CaseIterable {
    case normal, large, larger

    var title: LocalizedStringKey {
        switch self {
        case .normal: "عادي"
        case .large: "كبير"
        case .larger: "أكبر"
        }
    }

    var scale: Double {
        switch self {
        case .normal: 1
        case .large: 1.12
        case .larger: 1.24
        }
    }
}

extension View {
    /// مثال: Text("المظهر").appText(.largeTitle)
    func appText(_ style: AppTextStyle) -> some View {
        modifier(AppTextModifier(style: style))
    }
}

private struct AppTextModifier: ViewModifier {
    let style: AppTextStyle
    @Environment(\.appTextScale) private var scale
    @Environment(\.appWiderSpacing) private var widerSpacing
    @Environment(\.locale) private var locale
    // خط النظام بمقاس محدد ما يكبر مع إعداد الخط في الجوال، فنكبّره بهذا الرقم
    @ScaledMetric(relativeTo: .body) private var phoneScale = 1.0

    private var isEnglish: Bool { locale.language.languageCode == .english }

    private var font: Font {
        let size = style.size * scale
        return isEnglish
            ? .system(size: size * phoneScale, weight: style.weight.system)
            : .custom(style.weight.rawValue, size: size, relativeTo: .body)
    }

    private var lineFactor: Double {
        (style.lineHeight + (widerSpacing ? 5 : 0)) / style.size
    }

    // lineHeight يحط المسافة الزايدة تحت السطر، فيطلع الكلام مرفوع.
    // ننزّله شوي عشان يصير في النص مثل Sketch. الرقم مقاس على كل خط: 0.7 لـ Noto و0.6 لـ SF Pro.
    private var centering: Double {
        (lineFactor / 2 - (isEnglish ? 0.6 : 0.7)) * style.size * scale
    }

    func body(content: Content) -> some View {
        content
            .font(font)
            .lineHeight(.multiple(factor: lineFactor))
            .offset(y: centering)
    }
}
