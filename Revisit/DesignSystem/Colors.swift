import SwiftUI

/// أنماط التطبيق الثلاثة.
enum AppTheme: String, CaseIterable {
    case calm = "Calm"
    case ice = "Ice"
    case night = "Night"

    var title: LocalizedStringKey {
        switch self {
        case .calm: "هادئ"
        case .ice: "جليدي"
        case .night: "ليلي "
        }
    }

    var colorScheme: ColorScheme { self == .night ? .dark : .light }

    // اسم اللون في Assets = النمط + الدور، مثل CalmInk و NightInk.
    private func color(_ role: String) -> Color { Color(rawValue + role) }

    // الخلفية
    var top: Color { color("Top") }
    var middle: Color { color("Middle") }
    var bottom: Color { color("Bottom") }
    var glowTop: Color { color("GlowTop") }
    var glowBottom: Color { color("GlowBottom") }
    var background: LinearGradient {
        LinearGradient(colors: [top, middle, bottom], startPoint: .top, endPoint: .bottom)
    }

    // النصوص
    var ink: Color { color("Ink") }
    var muted: Color { color("Muted") }
    var hint: Color { color("Hint") }
    var link: Color { color("Link") }

    // الأزرار
    var primary: Color { color("Primary") }
    var onPrimary: Color { color("OnPrimary") }
    var secondary: Color { color("Secondary") }

    // البطاقات
    var surface: Color { color("Surface").opacity(self == .night ? 0.78 : 0.68) }
    var selected: Color { color("Selected") }
    var selectionBorder: Color { color("SelectionBorder") }
    var separator: Color { color("Separator") }
    var heroTop: Color { color("HeroTop") }
    var heroMiddle: Color { color("HeroMiddle") }
    var heroBottom: Color { color("HeroBottom") }
    var writingTint: Color { color("WritingTint") }

    // التقدّم
    var progressActive: Color { color("ProgressActive") }
    var progressRemaining: Color { color("ProgressRemaining") }

    // الحالات
    var danger: Color { color("Danger") }
    var onDanger: Color { self == .night ? top : onPrimary }
    var success: Color { color("Success") }
    var warning: Color { color("Warning") }

    // نقاط المشاعر
    var confusion: Color { color("Confusion") }
    var embarrassment: Color { color("Embarrassment") }
    var pressure: Color { color("Pressure") }
}

/// إعدادات العرض. تتحدد مرة وحدة من جذر التطبيق وتوصل لكل الشاشات.
extension EnvironmentValues {
    @Entry var appTheme: AppTheme = .calm
    @Entry var appTextScale: Double = 1
    @Entry var appWiderSpacing: Bool = false
    @Entry var appReduceMotion: Bool = false
}

/// خلفية كل الشاشات.
struct AppBackground: View {
    @Environment(\.appTheme) private var theme

    var body: some View {
        theme.background.ignoresSafeArea()
    }
}
