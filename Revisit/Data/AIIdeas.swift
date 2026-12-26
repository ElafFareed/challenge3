import Foundation

/// طلب أفكار عملية لموقف كتبه المستخدم.
struct AIIdeasRequest: Codable, Sendable {
    var freeText: String
    var reading: String   // القراءة المعروضة على الشاشة

    enum CodingKeys: String, CodingKey {
        case freeText = "free_text"
        case reading
    }
}

struct AIIdeasResponse: Codable, Sendable {
    var ideas: [String]
}
