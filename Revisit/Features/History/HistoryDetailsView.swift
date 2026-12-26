import SwiftUI

/// سجل واحد للقراءة فقط: ما كتبه المستخدم، وكل القراءات المحفوظة.
struct HistoryDetailsView: View {
    let id: UUID

    @Environment(HistoryViewModel.self) private var viewModel
    @Environment(\.appTheme) private var theme

    var body: some View {
        if let session = viewModel.session(id: id) {
            StepScreen(session.kind.title) {
                VStack(alignment: .leading, spacing: AppSpacing.xs) {
                    Text(verbatim: HistoryViewModel.dateText(session.date))
                        .appText(.caption)
                        .foregroundStyle(theme.muted)
                    Text(verbatim: session.text).appText(.bodyLarge)
                    if !session.context.isEmpty {
                        Text(verbatim: session.context)
                            .appText(.bodySecondary)
                            .foregroundStyle(theme.muted)
                    }
                }
                .textSelection(.enabled)
                .appCard()

                Text("تحليلات محتملة").appText(.sectionTitle)
                ForEach(Array(session.readings.enumerated()), id: \.offset) { _, reading in
                    Text(verbatim: reading)
                        .appText(.bodyLarge)
                        .textSelection(.enabled)
                        .appCard()
                }
            }
        } else {
            StepScreen("السجل") {
                Text("هذا السجل غير موجود.").appText(.body)
            }
        }
    }
}
