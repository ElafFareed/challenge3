import SwiftUI

struct RootView: View {
    @State private var router = AppRouter()
    @State private var reflectionViewModel = ReflectionViewModel()
    @State private var freeWritingViewModel = FreeWritingViewModel()
    @State private var messageAnalysisViewModel = MessageAnalysisViewModel()
    @State private var showSplash = true
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    var body: some View {
        if showSplash {
            SplashView { showSplash = false }
        } else if !hasSeenOnboarding {
            OnboardingView { hasSeenOnboarding = true }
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
                    route.destination
                }
            }
            .environment(router)
            .environment(reflectionViewModel)
            .environment(freeWritingViewModel)
            .environment(messageAnalysisViewModel)
            .onChange(of: router.path) {
                if router.path.isEmpty {
                    reflectionViewModel.reset()
                    freeWritingViewModel.reset()
                    messageAnalysisViewModel.reset()
                }
            }
        }
    }
}

#Preview {
    RootView()
}
