import SwiftUI

/// ProgressIndicator(current: 3, total: 4)
struct ProgressIndicator: View {
    let current: Int
    let total: Int
    var isOnboarding = false

    @Environment(\.appTheme) private var theme

    var body: some View {
        HStack(spacing: isOnboarding ? 9 : 7) {
            ForEach(1...total, id: \.self) { step in
                Capsule().fill(step <= current ? active : remaining)
            }
        }
        .frame(height: isOnboarding ? 4 : 5)
        .accessibilityElement()
        .accessibilityLabel("الخطوة \(current) من \(total)")
    }

    private var active: Color {
        isOnboarding ? Color(.brandAccent) : theme.progressActive
    }

    private var remaining: Color {
        isOnboarding ? Color(.brandAccent).opacity(0.22) : theme.progressRemaining
    }
}

#Preview {
    VStack(spacing: 24) {
        ProgressIndicator(current: 3, total: 4)
        ProgressIndicator(current: 1, total: 3, isOnboarding: true)
    }
    .padding()
    .environment(\.layoutDirection, .rightToLeft)
}

