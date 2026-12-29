import SwiftUI

struct RootView: View {
    @State private var router = AppRouter()
    @State private var reflectionViewModel: ReflectionViewModel
    @State private var freeWritingViewModel: FreeWritingViewModel
    @State private var messageAnalysisViewModel: MessageAnalysisViewModel
    @State private var historyViewModel: HistoryViewModel
    @State private var showSplash = true
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @Environment(\.scenePhase) private var scenePhase

    // كل الشاشات تحفظ في نفس المكان
    init() {
        let repository = ReflectionRepository(controller: .shared)
        _reflectionViewModel = State(initialValue: ReflectionViewModel(service: AIService.make(), repository: repository))
        _freeWritingViewModel = State(initialValue: FreeWritingViewModel(service: AIService.make(), repository: repository))
        _messageAnalysisViewModel = State(initialValue: MessageAnalysisViewModel(service: AIService.make(), repository: repository))
        _historyViewModel = State(initialValue: HistoryViewModel(repository: repository))
    }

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
            .environment(historyViewModel)
            .onChange(of: router.path) {
                // دخل المستخدم مسار فيه AI: نجهّز النموذج وهو يكتب
                if router.path.first?.usesAI == true { LocalLLMEngine.shared.prepare() }
                // نحفظ المسودة قبل ما نمسح الإجابات
                freeWritingViewModel.saveDraft()
                historyViewModel.load()
                if router.path.isEmpty {
                    reflectionViewModel.reset()
                    freeWritingViewModel.reset()
                    messageAnalysisViewModel.reset()
                }
            }
            // المستخدم طلع من التطبيق وهو يكتب
            .onChange(of: scenePhase) {
                if scenePhase == .background { freeWritingViewModel.saveDraft() }
            }
        }
    }
}

#Preview {
    RootView()
}
