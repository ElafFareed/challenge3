import SwiftUI

struct OnboardingView: View {
    let onFinished: () -> Void

    @State private var page = OnboardingPage.reflect
    @Environment(\.appTheme) private var theme

    var body: some View {
        VStack(spacing: 24) {
            HStack {
                if page != .reflect {
                    textButton("رجوع") { move(-1) }
                }
                Spacer()
                if page != .feelings {
                    textButton("تخطّي", action: onFinished)
                }
            }
            .frame(minHeight: 44)

            ProgressIndicator(
                current: page.rawValue + 1,
                total: OnboardingPage.allCases.count,
                isOnboarding: true
            )

            ScrollView {
                OnboardingPageView(page: page)
                    .id(page)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)
            }
            .scrollBounceBehavior(.basedOnSize)

            PrimaryButton(page == .feelings ? "ابدأ" : "التالي", kind: .brand) {
                if page == .feelings { onFinished() } else { move(1) }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 18)
        .background { AppBackground() }
    }

    private func move(_ step: Int) {
        page = OnboardingPage(rawValue: page.rawValue + step) ?? page
    }

    private func textButton(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .appText(.custom(15, .medium, 26))
                .foregroundStyle(theme.muted)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

#Preview("هادئ") {
    OnboardingView {}
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("جليدي") {
    OnboardingView {}
        .environment(\.appTheme, .ice)
        .environment(\.layoutDirection, .rightToLeft)
}

#Preview("ليلي") {
    OnboardingView {}
        .environment(\.appTheme, .night)
        .environment(\.layoutDirection, .rightToLeft)
        .preferredColorScheme(.dark)
}
