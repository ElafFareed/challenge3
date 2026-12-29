import Foundation

/// Input sent to the AI service for message interpretation.
struct AIMessageRequest: Codable, Sendable {

    // MARK: - Message Context

    var message: String
    var conversation: [AIChatLine]? = nil
    var sender: String? = nil
    var relationship: String? = nil
    var context: String? = nil

    // MARK: - User Experience

    var emotions: [String] = []
    var unclearParts: [String] = []

    /// لغة الرد. ما نرسلها للنموذج، نختار فيها التعليمات فقط
    var language = AppLanguage.current

    // MARK: - JSON Mapping

    enum CodingKeys: String, CodingKey {
        case message
        case conversation
        case sender
        case relationship
        case context
        case emotions
        case unclearParts = "unclear_parts"
    }
}
