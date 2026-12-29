import SwiftUI

/// كل وجهات التنقّل في التطبيق، بنفس ترتيب البروتوتايب.
enum Route: Hashable {
    // مسار «مررت بموقف أريد فهمه»
    case area
    case situation
    case details
    case feelings
    case result
    // نفس الخطوات، لكن مفتوحة من «تعديل ما اخترته»
    case editArea
    case editSituation
    case editDetails
    case editFeelings

    // مسار «رسالة أريد فهمها»
    case message

    // مسار «أكتب ما حدث بكلماتي»
    case writeFree
    case freeWritingAnalysis

    case history
    case historyDetails(UUID)
    case settings

    /// بداية المسارات اللي تنتهي برد من الـ AI.
    var usesAI: Bool {
        self == .area || self == .message || self == .writeFree
    }

    @ViewBuilder
    var destination: some View {
        switch self {
        case .area: AreaView()
        case .situation: SituationView()
        case .details: DetailsView()
        case .feelings: FeelingsView()
        case .result: ResultView()
        case .editArea: AreaView(isEditing: true)
        case .editSituation: SituationView(isEditing: true)
        case .editDetails: DetailsView(isEditing: true)
        case .editFeelings: FeelingsView(isEditing: true)
        case .message: MessageScreen()
        case .writeFree: WriteFreeView()
        case .freeWritingAnalysis: FreeWritingAnalysisView()
        case .history: HistoryView()
        case .historyDetails(let id): HistoryDetailsView(id: id)
        case .settings: SettingsScreen()
        }
    }
}
