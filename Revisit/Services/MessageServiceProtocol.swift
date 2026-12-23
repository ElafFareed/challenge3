import Foundation

/// ما يحتاجه مسار «رسالة أريد فهمها» من الذكاء الاصطناعي.
protocol MessageServiceProtocol {
    func readMessage(_ message: String) async throws -> String
    func suggestReply(to message: String) async throws -> String
}

/// خدمة وهمية مؤقتة إلى أن تجهز الخدمة الحقيقية.
struct MockMessageService: MessageServiceProtocol {
    var reading = "هذه قراءة تجريبية للرسالة."
    var reply = "هذا رد مقترح تجريبي."

    func readMessage(_ message: String) async throws -> String {
        reading
    }

    func suggestReply(to message: String) async throws -> String {
        reply
    }
}
