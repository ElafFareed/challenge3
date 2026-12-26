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
        ZStack {
            // الخلفية ثابتة، فما نعيد رسمها مع كل حركة
            MeshGradient(width: 3, height: 5, points: Self.meshPoints, colors: meshColors)
            TimelineView(.animation) { timeline in
                let frame = currentFrame(at: timeline.date)
                ZStack {
                    Canvas { context, size in
                        LogoDrawing(frame: frame).draw(in: context, size: size)
                    }
                    name(frame: frame).offset(y: 12)
                }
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
                let progress = easeOut((frame - 67 - Double(index) * 1.3) / 12)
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

/// يبدأ سريع ويهدى في النهاية، من ٠ إلى ١.
private func easeOut(_ value: Double) -> Double {
    1 - pow(1 - min(max(value, 0), 1), 3)
}

/// يرسم الخط والقلب والسهم حسب رقم الصورة. المسار من فيديو التصميم (٥٤٠ × ١١٦٨) بعد تنعيمه.
private struct LogoDrawing {
    let frame: Double

    private static let path: [(Double, Double)] = [
        // الدخول من أسفل اليمين
        (535, 1072), (476.1, 1061.1), (419, 1045), (363.4, 1025.9), (309.8, 1003.1), (258.3, 977.3),
        (209.8, 947.5), (164.8, 913.6), (125.5, 874.1), (98.5, 825.2), (100.4, 768.8), (135, 725.3),
        (185.8, 707.4), (237.4, 714.5), (282.8, 737.3), (319.4, 769.1), (343.6, 817.3), (307, 857.3),
        (258.1, 846.9), (222.8, 819.3), (204.2, 778.8), (203.5, 736.3), (217.5, 697.4), (244.4, 668.2),
        (276.8, 648.3), (309, 633.3), (335.9, 604.9), (316.8, 572.2), (293.6, 552.1),
        // القلب
        (270.5, 533.1), (248.3, 515.1), (227.3, 496.2), (208.2, 476.1), (195.3, 451.9), (190.6, 425.4),
        (195.9, 399.5), (211.6, 378.5), (236.6, 370.5), (260.1, 380.8), (272.8, 401.3), (281.2, 422.1),
        (288.6, 444.8), (268.7, 464), (253, 442.3), (259.8, 422.5), (266.9, 404.5), (276.1, 387.9),
        (290.1, 375.7), (307.8, 372.2), (324.1, 377.4), (336, 388.5), (343.4, 401.9), (346.9, 416),
        (347.1, 429.7), (345.1, 442.4), (341.6, 453.9), (337.1, 464.2), (331.9, 473.3), (326.5, 481.2),
        (321.1, 488), (315.9, 494), (311.2, 499.2), (307, 503.7), (303.4, 507.5), (300.3, 510.7),
        (298, 513)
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
            // نقاط قريبة جدًا من بعض، عشان ما تبان زوايا
            for step in 1...6 {
                line.addLine(to: point(at: position + (next - position) * Double(step) / 6))
            }
            let width = min(18, 7 + 0.55 * position)
            context.stroke(line, with: .color(color(at: position)), style: stroke(width))
            position = next
        }

        // السهم
        let arrow = easeOut((frame - 65) / 9)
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

    /// نقطة على منحنى ناعم (B-spline). النقاط تسحب الخط ناحيتها بدون ما تكسره.
    private func point(at position: Double) -> CGPoint {
        let index = min(Int(position), Self.path.count - 2)
        let f = position - Double(index)
        // وزن كل نقطة من الأربع القريبة، ومجموعها ١
        let weights = [
            pow(1 - f, 3) / 6,
            (3 * pow(f, 3) - 6 * f * f + 4) / 6,
            (-3 * pow(f, 3) + 3 * f * f + 3 * f + 1) / 6,
            pow(f, 3) / 6
        ]
        var result = CGPoint.zero
        for (offset, weight) in weights.enumerated() {
            let control = controlPoint(index - 1 + offset)
            result.x += weight * control.0
            result.y += weight * control.1
        }
        return result
    }

    /// قبل البداية وبعد النهاية نكمّل الخط على نفس اتجاهه.
    private func controlPoint(_ index: Int) -> (Double, Double) {
        let path = Self.path
        let last = path.count - 1
        if index < 0 { return (2 * path[0].0 - path[1].0, 2 * path[0].1 - path[1].1) }
        if index > last { return (2 * path[last].0 - path[last - 1].0, 2 * path[last].1 - path[last - 1].1) }
        return path[index]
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
