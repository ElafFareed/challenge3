import Foundation

/// Input sent to the AI service for situation reflection.
struct AIReflectionRequest: Codable, Sendable {

    /// خيار المستخدم إذا ما قدر يحدد شعوره
    static let unknownFeeling = "لا أعرف ماذا أشعر"

    // MARK: - Situation Context

    var whatHappened: String
    var location: String? = nil
    var people: [String] = []
    var spokenWords: String? = nil
    var additionalContext: String? = nil

    // MARK: - Emotional State

    var emotions: [String] = []
    var bodySensations: [String] = []

    // MARK: - Reflection Regeneration

    var previousReadings: [String]? = nil
    var rejectedReadings: [String]? = nil
    var userFeedback: String? = nil

    /// لغة الرد. ما نرسلها للنموذج، نختار فيها التعليمات فقط
    var language = AppLanguage.current

    // MARK: - JSON Mapping

    enum CodingKeys: String, CodingKey {
        case whatHappened = "situation"
        case location
        case people
        case spokenWords = "spoken_words"
        case additionalContext = "additional_context"
        case emotions
        case bodySensations = "body_sensations"
        case previousReadings = "previous_readings"
        case rejectedReadings = "rejected_readings"
        case userFeedback = "user_feedback"
    }
}
