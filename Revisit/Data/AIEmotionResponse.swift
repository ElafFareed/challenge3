import Foundation

/// Structured output from the AI emotion exploration service.
struct AIEmotionResponse: Codable, Sendable {

    // MARK: - General Result

    var status: String
    var limitations: [String]
    var userNotice: String
    var summary: String

    // MARK: - Emotional Exploration

    var reportedEmotions: [String]
    var possibleEmotions: [AIPossibleEmotion]
    var reportedPhysicalSensations: [String]
    var relatedFactors: [String]
    var possibleNeeds: [String]

    // MARK: - Interpretations

    var readings: [AIReading]

    // MARK: - JSON Mapping

    enum CodingKeys: String, CodingKey {
        case status
        case limitations
        case userNotice = "user_notice"
        case summary
        case reportedEmotions = "reported_emotions"
        case possibleEmotions = "possible_emotions"
        case reportedPhysicalSensations = "reported_physical_sensations"
        case relatedFactors = "related_factors"
        case possibleNeeds = "possible_needs"
        case readings
    }
}

// MARK: - Possible Emotion

struct AIPossibleEmotion: Codable, Sendable {

    var emotion: String
    var supportingFactors: [String]

    enum CodingKeys: String, CodingKey {
        case emotion
        case supportingFactors = "supporting_factors"
    }
}
