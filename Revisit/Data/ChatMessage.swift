import Foundation

/// رسالة واحدة في المحادثة: وصلت المستخدم، أو كتبها هو.
struct ChatMessage: Identifiable, Equatable, Sendable {
    let id = UUID()
    let isMine: Bool
    var text = ""

    var trimmedText: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
}

extension [ChatMessage] {
    /// بدون الفقاعات الفاضية
    var written: [ChatMessage] { filter { !$0.trimmedText.isEmpty } }

    /// آخر رسالة وصلت المستخدم، وهي اللي نفسّرها ونرد عليها
    var lastReceived: String? { written.last { !$0.isMine }?.trimmedText }

    /// المحادثة بالترتيب للـ AI. تكون nil إذا فيه رسالة واحدة فقط
    func forAI(in language: AppLanguage = .current) -> [AIChatLine]? {
        let user = language == .arabic ? "أنت" : "You"
        let sender = language == .arabic ? "المرسل" : "Sender"
        return written.count > 1
            ? written.map { AIChatLine(from: $0.isMine ? user : sender, text: $0.trimmedText) }
            : nil
    }

    /// المحادثة كنص واحد للسجل
    func historyText(in language: AppLanguage = .current) -> String {
        guard written.count > 1 else { return written.first?.trimmedText ?? "" }
        let me = language == .arabic ? "أنا: " : "Me: "
        let them = language == .arabic ? "وصلتني: " : "Them: "
        return written.map { ($0.isMine ? me : them) + $0.trimmedText }.joined(separator: "\n")
    }
}

/// سطر من المحادثة كما نرسله للـ AI، عشان يعرف من قال ماذا.
struct AIChatLine: Codable, Equatable, Sendable {
    var from: String
    var text: String
}
