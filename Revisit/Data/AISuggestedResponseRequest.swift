import Foundation

/// Input for generating a response based on the user's intentions.
struct AISuggestedResponseRequest: Codable, Sendable {

    // MARK: - Context

    var originalMessage: String? = nil
    var conversation: [AIChatLine]? = nil
    var originalSituation: String? = nil
    var recipient: String? = nil

    // MARK: - User Intentions

    var userIntention: String
    var communicationGoal: String? = nil
    var personalBoundaries: [String] = []

    // MARK: - Response Preferences

    var preferredTone: String? = nil
    var preferredLength: String? = nil

    /// لغة الرد. ما نرسلها للنموذج، نختار فيها التعليمات فقط
    var language = AppLanguage.current

    // MARK: - JSON Mapping

    enum CodingKeys: String, CodingKey {
        case originalMessage = "original_message"
        case conversation
        case originalSituation = "original_situation"
        case recipient
        case userIntention = "user_intention"
        case communicationGoal = "communication_goal"
        case personalBoundaries = "personal_boundaries"
        case preferredTone = "preferred_tone"
        case preferredLength = "preferred_length"
    }
}
