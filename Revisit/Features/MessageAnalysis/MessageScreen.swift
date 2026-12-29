import SwiftUI

/// يربط تصميم MessageView بالمنطق في MessageAnalysisViewModel.
struct MessageScreen: View {
    @Environment(MessageAnalysisViewModel.self) private var viewModel

    var body: some View {
        MessageView(
            analyze: { messages in
                try await viewModel.analyze(messages)
            },
            suggestReply: { messages, tone in
                try await viewModel.suggestReply(to: messages, tone: tone)
            }
        )
    }
}

#Preview {
    MessageScreen()
        .environment(MessageAnalysisViewModel())
        .environment(\.layoutDirection, .rightToLeft)
}
