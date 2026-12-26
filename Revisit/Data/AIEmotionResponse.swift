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

// MARK: - Optional Fields

// النموذج يكتب فقط ما نعرضه، فالحقول الباقية تأخذ قيمة فارغة إذا غابت.
extension AIEmotionResponse {

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        func list(_ key: CodingKeys) throws -> [String] {
            try values.decodeIfPresent([String].self, forKey: key) ?? []
        }
        status = try values.decode(String.self, forKey: .status)
        limitations = try list(.limitations)
        userNotice = try values.decodeIfPresent(String.self, forKey: .userNotice) ?? ""
        summary = try values.decodeIfPresent(String.self, forKey: .summary) ?? ""
        reportedEmotions = try list(.reportedEmotions)
        possibleEmotions = try values.decodeIfPresent([AIPossibleEmotion].self, forKey: .possibleEmotions) ?? []
        reportedPhysicalSensations = try list(.reportedPhysicalSensations)
        relatedFactors = try list(.relatedFactors)
        possibleNeeds = try list(.possibleNeeds)
        readings = try values.decodeIfPresent([AIReading].self, forKey: .readings) ?? []
    }
}

extension AIPossibleEmotion {

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        emotion = try values.decode(String.self, forKey: .emotion)
        supportingFactors = try values.decodeIfPresent([String].self, forKey: .supportingFactors) ?? []
    }
}
