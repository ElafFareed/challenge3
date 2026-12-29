import Foundation

/// طلب أفكار عملية لموقف كتبه المستخدم.
struct AIIdeasRequest: Codable, Sendable {
    var freeText: String
    var reading: String   // القراءة المعروضة على الشاشة
    /// لغة الرد. ما نرسلها للنموذج، نختار فيها التعليمات فقط
    var language = AppLanguage.current

    enum CodingKeys: String, CodingKey {
        case freeText = "free_text"
        case reading
    }
}

struct AIIdeasResponse: Codable, Sendable {
    var ideas: [String]
}
