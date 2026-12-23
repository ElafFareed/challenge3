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
            Text("Splash")
                .font(.largeTitle)
                .task {
                    try? await Task.sleep(for: .seconds(2))
                    showSplash = false
                }
        } else if !hasSeenOnboarding {
            VStack(spacing: 20) {
                Text("Onboarding")
                    .font(.largeTitle)
                Button("ابدأ") {
                    hasSeenOnboarding = true
                }
                .buttonStyle(.borderedProminent)
            }
        } else {
            NavigationStack(path: $router.path) {
                HomeView()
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
