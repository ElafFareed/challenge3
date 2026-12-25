import SwiftUI

/// يربط تصميم MessageView بالمنطق في MessageAnalysisViewModel.
struct MessageScreen: View {
    @Environment(MessageAnalysisViewModel.self) private var viewModel

    var body: some View {
        MessageView(
            analyze: { message in
                try await viewModel.analyze(message)
            },
            suggestReply: { message, tone in
                try await viewModel.suggestReply(to: message, tone: tone)
            }
        )
    }
}

#Preview {
    MessageScreen()
        .environment(MessageAnalysisViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
