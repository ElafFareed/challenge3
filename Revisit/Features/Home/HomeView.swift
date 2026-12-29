import SwiftUI

struct HomeView: View {
    var onReflect: () -> Void = {}
    var onMessage: () -> Void = {}
    var onFreeWriting: () -> Void = {}
    var onHistory: () -> Void = {}
    var onSettings: () -> Void = {}

    @Environment(\.appTheme) private var theme

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    CircleIconButton(icon: "slider.horizontal.3", label: "المظهر", size: 46, action: onSettings)
                    Spacer()
                    CircleIconButton(icon: "clock.arrow.circlepath", label: "السجل", size: 46, action: onHistory)
                }

                Text("اختر ما يناسبك للبدء")
                    .appText(.screenTitle)
                    .foregroundStyle(theme.ink)
                    .padding(.bottom, 16)

                bigCard

                HStack(spacing: 14) {
                    smallCard("وصلتني رسالة أريد فهمها", tint: theme.heroBottom, action: onMessage)
                    smallCard("أكتب ما حدث بكلماتي", tint: theme.writingTint, action: onFreeWriting)
                }
                .fixedSize(horizontal: false, vertical: true) // نفس الارتفاع للبطاقتين
            }
            .padding(.horizontal, AppSpacing.screenSide)
            .padding(.top, 12)
            .padding(.bottom, 18)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background { glowingBackground }
    }

    private var bigCard: some View {
        Button(action: onReflect) {
            VStack(alignment: .leading, spacing: 8) {
                Spacer()
                Text("مررت بموقف أريد فهمه")
                    .appText(.custom(32, .bold, 44))
                    .foregroundStyle(theme.ink)
                HStack {
                    Text("افهم الموقف خطوة بخطوة")
                        .appText(.custom(17, .regular, 29))
                        .foregroundStyle(theme.muted)
                    Spacer()
                    arrow(size: 48)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(24)
            .frame(maxWidth: .infinity, minHeight: 366)
            .background {
                // overlay يخلي الرسمة تنقص على حدود البطاقة بالضبط
                Color.clear
                    .overlay {
                        Image(.homeArt)
                            .resizable()
                            .scaledToFill()
                            .scaleEffect(1.15)
                            .offset(x: 8, y: -10) // في العربي x الموجب يحرّك لليسار
                    }
                    .mask(artFade)
                    .clipShape(.rect(cornerRadius: 42))
            }
            .background {
                GlassBackground(radius: 42, fill: Gradient(stops: [
                    .init(color: theme.heroTop.opacity(0.92), location: 0),
                    .init(color: theme.heroMiddle.opacity(0.69), location: 0.55),
                    .init(color: theme.heroBottom.opacity(0.72), location: 1)
                ]))
            }
            .contentShape(.rect(cornerRadius: 42))
        }
        .buttonStyle(.plain)
    }

    /// في الليلي النص والرسمة كلهم فاتحين، فنخفّت الرسمة خلف النص عشان ينقرأ.
    private var artFade: LinearGradient {
        let isNight = theme == .night
        return LinearGradient(
            stops: [
                .init(color: .black.opacity(isNight ? 0.85 : 1), location: 0),
                .init(color: .black.opacity(isNight ? 0.7 : 1), location: 0.3),
                .init(color: .black.opacity(isNight ? 0.12 : 1), location: 0.54)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private func smallCard(
        _ title: LocalizedStringKey,
        tint: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Spacer()
                Text(title)
                    .appText(.custom(18, .bold, 28))
                    .foregroundStyle(theme.ink)
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 4)
                arrow(size: 36)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 166, maxHeight: .infinity)
            .background {
                GlassBackground(radius: 36, fill: Gradient(colors: [
                    tint.opacity(0.9), theme.glassSheen.opacity(0.35)
                ]))
            }
            .contentShape(.rect(cornerRadius: 36))
        }
        .buttonStyle(.plain)
    }

    private func arrow(size: CGFloat) -> some View {
        Image(systemName: "chevron.forward")
            .fontWeight(.semibold)
            .foregroundStyle(theme.link)
            .frame(width: size, height: size)
            .background {
                GlassBackground(
                    radius: size / 2,
                    fill: Gradient(colors: [theme.glassEdge.opacity(0.88), theme.glassSheen.opacity(0.35)]),
                    isRaised: false
                )
            }
            .accessibilityHidden(true)
    }

    private var glowingBackground: some View {
        ZStack {
            theme.background
            RadialGradient(
                colors: [theme.glowTop.opacity(0.67), .clear],
                center: UnitPoint(x: 1, y: 0), startRadius: 0, endRadius: 320
            )
            RadialGradient(
                colors: [theme.glowBottom.opacity(0.69), .clear],
                center: UnitPoint(x: 0, y: 1), startRadius: 0, endRadius: 320
            )
        }
        .environment(\.layoutDirection, .leftToRight) // عشان ما ينعكس التوهّج في العربي
        .ignoresSafeArea()
    }
}

#Preview("هادئ") {
    HomeView(onReflect: {}, onMessage: {}, onFreeWriting: {}, onHistory: {}, onSettings: {})
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("جليدي") {
    HomeView()
        .environment(\.appTheme, .ice)
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("ليلي") {
    HomeView(onReflect: {}, onMessage: {}, onFreeWriting: {}, onHistory: {}, onSettings: {})
        .environment(\.appTheme, .night)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}

// للتجربة فقط: يفتح كل الشاشات مربوطة ببعض.
#Preview("التطبيق كامل") {
    @Previewable @State var router = AppRouter()
    @Previewable @State var showSplash = true
    @Previewable @State var showOnboarding = true
    @Previewable @AppStorage("appTheme") var theme = AppTheme.calm
    @Previewable @AppStorage("textSize") var textSize = AppTextSize.normal
    @Previewable @AppStorage("widerSpacing") var widerSpacing = false
    @Previewable @AppStorage("reduceMotion") var reduceMotion = false

    ZStack {
        if showSplash {
            SplashView { showSplash = false }
        } else if showOnboarding {
            OnboardingView { showOnboarding = false }
        } else {
            NavigationStack(path: $router.path) {
                HomeView(
                    onReflect: { router.push(.area) },
                    onMessage: { router.push(.message) },
                    onFreeWriting: { router.push(.writeFree) },
                    onHistory: { router.push(.history) },
                    onSettings: { router.push(.settings) }
                )
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: Route.self) { route in
                    if case .message = route {
                        MessageView(
                            analyze: { _ in ["قراءة تجريبية أولى.", "قراءة تجريبية ثانية."] },
                            suggestReply: { _, _ in "هذا رد تجريبي." }
                        )
                    } else {
                        route.destination
                    }
                }
            }
        }
    }
    .environment(router)
    .environment(\.appTheme, theme)
    .environment(\.appTextScale, textSize.scale)
    .environment(\.appWiderSpacing, widerSpacing)
    .environment(\.appReduceMotion, reduceMotion)
    .environment(\.layoutDirection, .rightToLeft)
    .environment(\.locale, Locale(identifier: "ar"))
    .preferredColorScheme(theme.colorScheme)
}
