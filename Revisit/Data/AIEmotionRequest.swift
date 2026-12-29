import Foundation

/// Input for exploring emotions through free writing.
struct AIEmotionRequest: Codable, Sendable {

    // MARK: - Free Writing

    var freeText: String

    // MARK: - Emotional Context

    var emotions: [String] = []
    var physicalSensations: [String] = []

    /// لغة الرد. ما نرسلها للنموذج، نختار فيها التعليمات فقط
    var language = AppLanguage.current

    // MARK: - JSON Mapping

    enum CodingKeys: String, CodingKey {
        case freeText = "free_text"
        case emotions
        case physicalSensations = "physical_sensations"
    }
}
