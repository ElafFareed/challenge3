import Foundation

/// Structured output returned by the AI response generation service.
struct AISuggestedResponse: Codable, Sendable {

    var status: String
    var limitations: [String]
    var userNotice: String

    var understoodIntention: String
    var responseType: String
    var tone: String
    var suggestedResponse: String

    // MARK: - JSON Mapping

    enum CodingKeys: String, CodingKey {
        case status
        case limitations
        case userNotice = "user_notice"
        case understoodIntention = "understood_intention"
        case responseType = "response_type"
        case tone
        case suggestedResponse = "suggested_response"
    }
}
