import SwiftUI

/// شاشة البداية: خط يدخل من أسفل اليمين، يرسم القلب، ثم يظهر الاسم.
struct SplashView: View {
    var onFinished: () -> Void = {}

    // نفس القيمة اللي تنحفظ من صفحة المظهر.
    @AppStorage("appTheme") private var theme = AppTheme.calm
    @State private var startDate: Date?
    @State private var isLeaving = false
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @AppStorage("reduceMotion") private var appReduceMotion = false

    private var reduceMotion: Bool { systemReduceMotion || appReduceMotion }

    var body: some View {
        TimelineView(.animation) { timeline in
            let frame = currentFrame(at: timeline.date)
            ZStack {
                MeshGradient(width: 3, height: 5, points: Self.meshPoints, colors: meshColors)
                Canvas { context, size in
                    LogoDrawing(frame: frame).draw(in: context, size: size)
                }
                name(frame: frame).offset(y: 12)
            }
        }
        .ignoresSafeArea()
        .environment(\.layoutDirection, .leftToRight)
        .opacity(isLeaving ? 0 : 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Revisit")
        .task { await play() }
    }

    private func play() async {
        startDate = .now
        try? await Task.sleep(for: .seconds(reduceMotion ? 1 : 3.4))
        if Task.isCancelled { return }
        withAnimation(.easeOut(duration: 0.22)) {
            isLeaving = true
        } completion: {
            onFinished()
        }
    }

    /// الفيديو ٣٠ صورة في الثانية. مع تقليل الحركة نعرض الشعار مكتمل.
    private func currentFrame(at date: Date) -> Double {
        if reduceMotion { return 107 }
        guard let startDate else { return 0 }
        return date.timeIntervalSince(startDate) * 30
    }

    // MARK: الاسم حرف حرف

    private func name(frame: Double) -> some View {
        HStack(spacing: 0) {
            ForEach(Array("Revisit".enumerated()), id: \.offset) { index, letter in
                let progress = min(max((frame - 67 - Double(index) * 1.3) / 10, 0), 1)
                Text(String(letter))
                    .opacity(progress)
                    .offset(y: 8 * (1 - progress))
            }
        }
        .font(.system(size: 41, weight: .bold, design: .rounded))
        .foregroundStyle(theme.ink)
    }

    // MARK: الخلفية

    private static let meshPoints: [SIMD2<Float>] = [
        [0, 0], [0.5, 0], [1, 0],
        [0, 0.25], [0.5, 0.25], [1, 0.25],
        [0, 0.5], [0.5, 0.5], [1, 0.5],
        [0, 0.75], [0.5, 0.75], [1, 0.75],
        [0, 1], [0.5, 1], [1, 1]
    ]

    private var meshColors: [Color] {
        let values: [Int] = switch theme {
        case .calm: [
            0xF2F5FE, 0xE9F2FE, 0xDEEDFE,
            0xF0F5FD, 0xE6F0FD, 0xDDECFE,
            0xEDECFB, 0xEBEAFB, 0xEAECFC,
            0xE6DEFC, 0xE6DCFB, 0xEAE1F9,
            0xE9E3FC, 0xECE6FD, 0xF2F0FC
        ]
        case .ice: [
            0xA0CBF7, 0xA0CBF7, 0xA0CBF7,
            0xC6E3FD, 0xC6E4FD, 0xC5E4FD,
            0xF1D5FB, 0xEFD6FB, 0xEAD8FA,
            0xABC2FA, 0xABC2FA, 0xA9C3FA,
            0x418CF8, 0x418CF8, 0x418CF8
        ]
        case .night: [
            0x271D73, 0x271D73, 0x271D73,
            0x4B35AA, 0x4834A8, 0x4230A3,
            0x714EDD, 0x6749D5, 0x5241C3,
            0x574BCE, 0x5348C8, 0x4944C1,
            0x223791, 0x223791, 0x213791
        ]
        }
        return values.map { value in
            Color(
                red: Double(value >> 16 & 0xFF) / 255,
                green: Double(value >> 8 & 0xFF) / 255,
                blue: Double(value & 0xFF) / 255
            )
        }
    }
}

/// يرسم الخط والقلب والسهم حسب رقم الصورة. المسار مأخوذ من فيديو التصميم (٥٤٠ × ١١٦٨).
private struct LogoDrawing {
    let frame: Double

    private static let path: [(Double, Double)] = [
        // الدخول من أسفل اليمين
        (535, 1072), (501, 1066), (441, 1051), (373, 1029), (314, 1004), (259, 977),
        (207, 944), (160, 907), (121, 863), (98, 807), (113, 754), (155, 718),
        (211, 711), (263, 729), (306, 760), (337, 801), (329, 846), (280, 851),
        (237, 832), (211, 793), (204, 748), (220, 695), (240, 671), (272, 648),
        (309, 635), (335, 612), (321, 582), (301, 560), (284, 544),
        // القلب
        (270, 533), (251, 517), (234, 502), (218, 486), (204, 468), (196, 449),
        (192, 428), (195, 407), (204, 388), (221, 375), (241, 373), (259, 382),
        (271, 399), (278, 417), (284, 436), (284, 452), (270, 461), (255, 452),
        (256, 434), (263, 416), (270, 399), (280, 383), (294, 375), (311, 373),
        (326, 380), (337, 391), (344, 406), (347, 420), (346, 435), (343, 449),
        (338, 462), (332, 473), (325, 483), (317, 493), (310, 500), (304, 507), (298, 513)
    ]
    private static let heartStart = 29.0
    private static let pathEnd = 65.0

    func draw(in context: GraphicsContext, size: CGSize) {
        var context = context
        let scale = size.width / 540
        context.translateBy(x: size.width / 2, y: size.height / 2)
        context.scaleBy(x: scale, y: scale)
        context.translateBy(x: -270, y: -584)

        // رأس الخط يتقدم، وذيله يلحقه لين بداية القلب.
        let head = min(max(frame - 0.5, 0), Self.pathEnd)
        let t = min(max((frame - 12) / 31.5, 0), 1)
        var position = Self.heartStart * t * t * (3 - 2 * t)

        while position < head {
            let next = min(position + 0.25, head)
            var line = Path()
            line.move(to: point(at: position))
            line.addLine(to: point(at: next))
            let width = min(18, 7 + 0.55 * position)
            context.stroke(line, with: .color(color(at: position)), style: stroke(width))
            position = next
        }

        // السهم
        let arrow = min(max((frame - 66) / 4, 0), 1)
        if arrow > 0 {
            var line = Path()
            line.move(to: CGPoint(x: 298 + 3 * arrow, y: 513 - 28 * arrow))
            line.addLine(to: CGPoint(x: 298, y: 513))
            line.addLine(to: CGPoint(x: 298 + 28 * arrow, y: 513))
            context.stroke(line, with: .color(Color(.brandBlue)), style: stroke(18))
        }
    }

    private func stroke(_ width: Double) -> StrokeStyle {
        StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round)
    }

    /// وردي ← بنفسجي ← أزرق على طول القلب.
    private func color(at position: Double) -> Color {
        let pink = Color(.brandPink)
        let purple = Color(.brandPurple)
        let blue = Color(.brandBlue)
        let periwinkle = Color(red: 0.435, green: 0.525, blue: 0.863)

        return switch position {
        case ..<29: pink
        case ..<40: pink.mix(with: purple, by: (position - 29) / 11, in: .device)
        case ..<50: purple.mix(with: periwinkle, by: (position - 40) / 10, in: .device)
        default: periwinkle.mix(with: blue, by: (position - 50) / 15, in: .device)
        }
    }

    /// نقطة ناعمة بين نقاط المسار (Catmull-Rom).
    private func point(at position: Double) -> CGPoint {
        let index = min(Int(position), Self.path.count - 2)
        let f = position - Double(index)
        let a = Self.path[max(index - 1, 0)]
        let b = Self.path[index]
        let c = Self.path[index + 1]
        let d = Self.path[min(index + 2, Self.path.count - 1)]
        return CGPoint(
            x: smooth(a.0, b.0, c.0, d.0, f),
            y: smooth(a.1, b.1, c.1, d.1, f)
        )
    }

    private func smooth(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ f: Double) -> Double {
        let linear = c - a
        let square = 2 * a - 5 * b + 4 * c - d
        let cube = 3 * (b - c) + d - a
        return b + 0.5 * f * (linear + f * (square + f * cube))
    }
}

#Preview("هادئ") {
    let store = UserDefaults(suiteName: "preview-calm")!
    let _ = store.set(AppTheme.calm.rawValue, forKey: "appTheme")
    SplashView().defaultAppStorage(store)
}

#Preview("جليدي") {
    let store = UserDefaults(suiteName: "preview-ice")!
    let _ = store.set(AppTheme.ice.rawValue, forKey: "appTheme")
    SplashView().defaultAppStorage(store)
}

#Preview("ليلي") {
    let store = UserDefaults(suiteName: "preview-night")!
    let _ = store.set(AppTheme.night.rawValue, forKey: "appTheme")
    SplashView().defaultAppStorage(store)
}
