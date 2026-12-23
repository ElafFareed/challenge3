import SwiftUI

enum OnboardingPage: Int, CaseIterable {
    case reflect, message, feelings

    var image: ImageResource {
        switch self {
        case .reflect: .reflect
        case .message: .conversation
        case .feelings: .heart
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .reflect: "مررت بموقف محيّر؟"
        case .message: "وصلتك رسالة غير واضحة؟"
        case .feelings: "افهم مشاعرك"
        }
    }

    var details: LocalizedStringKey {
        switch self {
        case .reflect: "نراجعه معًا خطوة بخطوة."
        case .message: "نساعدك على فهم المقصود واختيار ردك."
        case .feelings: "اختر ما شعرت به، ورتّب أفكارك بكلماتك."
        }
    }

    /// مسار القلم فوق الرسمة، مأخوذ من الصورة نفسها (792 × 792).
    var mainLine: [(Double, Double)] {
        switch self {
        case .reflect: [
            (392, 410), (407, 360), (376, 329), (341, 349), (330, 390), (351, 447), (420, 472),
            (503, 433), (530, 350), (497, 264), (439, 225), (370, 212), (271, 241), (202, 321),
            (182, 412), (200, 500), (263, 576), (340, 610), (408, 617), (502, 599), (565, 559),
            (590, 525)
        ]
        case .message: [
            (240, 628), (258, 580), (239, 539), (179, 460), (165, 385), (189, 290), (261, 218),
            (403, 186), (534, 213), (610, 283), (635, 380), (609, 469), (529, 538), (403, 564),
            (300, 611), (240, 628)
        ]
        case .feelings: [
            (394, 600), (299, 511), (227, 406), (208, 325), (235, 240), (310, 205), (394, 245),
            (434, 303), (442, 345), (429, 380), (394, 394), (359, 380), (346, 345), (358, 291),
            (394, 245), (480, 205), (560, 245), (583, 330), (560, 430), (505, 520)
        ]
        }
    }

    /// الخط الثاني، موجود في رسمة الرسالة فقط.
    var innerLine: [(Double, Double)] {
        guard self == .message else { return [] }
        return [
            (262, 394), (330, 391), (400, 365), (434, 322), (404, 286), (374, 303), (364, 335),
            (380, 398), (430, 424), (492, 404), (545, 358)
        ]
    }
}

/// قالب صفحة وحدة من الجولة.
struct OnboardingPageView: View {
    let page: OnboardingPage

    @Environment(\.appTheme) private var theme

    var body: some View {
        VStack(spacing: 12) {
            OnboardingDrawing(page: page)
                .padding(.bottom, 4)
            Text(page.title)
                .appText(.custom(25, .bold, 43))
                .foregroundStyle(theme.ink)
            Text(page.details)
                .appText(.custom(17, .regular, 30))
                .foregroundStyle(theme.muted)
        }
        .multilineTextAlignment(.center)
    }
}

/// الرسمة تنرسم كأنها بقلم، والسهم يظهر في الأخير.
private struct OnboardingDrawing: View {
    let page: OnboardingPage

    @State private var mainProgress = 0.0
    @State private var innerProgress = 0.0
    @State private var isFinished = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @Environment(\.appReduceMotion) private var appReduceMotion

    private let pen = StrokeStyle(lineWidth: 15.7, lineCap: .round, lineJoin: .round)

    var body: some View {
        Image(page.image)
            .resizable()
            .scaledToFit()
            .frame(width: 264, height: 264)
            .mask {
                ZStack {
                    PenPath(points: page.mainLine)
                        .trim(from: 0, to: mainProgress)
                        .stroke(style: pen)
                    PenPath(points: page.innerLine)
                        .trim(from: 0, to: innerProgress)
                        .stroke(style: pen)
                    // في الأخير تظهر الصورة كاملة، ومعها رأس السهم.
                    Rectangle().opacity(isFinished ? 1 : 0)
                }
            }
            .environment(\.layoutDirection, .leftToRight) // عشان ما ينعكس المسار في العربي
            .accessibilityHidden(true)
            .onAppear(perform: draw)
    }

    private func draw() {
        if systemReduceMotion || appReduceMotion {
            isFinished = true
            return
        }
        withAnimation(.easeInOut(duration: 1.25)) { mainProgress = 1 }
        withAnimation(.easeInOut(duration: 0.8)) { innerProgress = 1 }
        withAnimation(.easeOut(duration: 0.25).delay(1.15)) { isFinished = true }
    }
}

/// يوصل النقاط بخط ناعم.
private struct PenPath: Shape {
    let points: [(Double, Double)]

    func path(in rect: CGRect) -> Path {
        let scale = rect.width / 792
        let dots = points.map { CGPoint(x: $0.0 * scale, y: $0.1 * scale) }
        var path = Path()
        guard dots.count > 1 else { return path }

        path.move(to: dots[0])
        for i in 0..<(dots.count - 1) {
            let before = dots[max(i - 1, 0)]
            let start = dots[i]
            let end = dots[i + 1]
            let after = dots[min(i + 2, dots.count - 1)]
            path.addCurve(
                to: end,
                control1: CGPoint(x: start.x + (end.x - before.x) / 6, y: start.y + (end.y - before.y) / 6),
                control2: CGPoint(x: end.x - (after.x - start.x) / 6, y: end.y - (after.y - start.y) / 6)
            )
        }
        return path
    }
}

#Preview("هادئ") {
    OnboardingPageView(page: .reflect)
        .environment(\.layoutDirection, .rightToLeft)
}

// الصفحة بدون خلفية، فنحط خلفية النمط عشان تبان الألوان.
#Preview("جليدي") {
    OnboardingPageView(page: .message)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { AppBackground() }
        .environment(\.appTheme, .ice)
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("ليلي") {
    OnboardingPageView(page: .feelings)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { AppBackground() }
        .environment(\.appTheme, .night)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
