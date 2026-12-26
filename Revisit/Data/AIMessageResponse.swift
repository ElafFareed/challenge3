import Foundation

/// Structured response returned by the AI message analysis service.
struct AIMessageResponse: Codable, Sendable {

    var status: String
    var limitations: [String]
    var userNotice: String
    var literalMeaning: String
    var possibleTones: [String]
    var readings: [AIMessageReading]

    enum CodingKeys: String, CodingKey {
        case status
        case limitations
        case userNotice = "user_notice"
        case literalMeaning = "literal_meaning"
        case possibleTones = "possible_tones"
        case readings
    }
}

// MARK: - Individual Message Reading

struct AIMessageReading: Codable, Sendable {

    var text: String
    var supportingEvidence: [String]
    var perspective: String

    enum CodingKeys: String, CodingKey {
        case text
        case supportingEvidence = "supporting_evidence"
        case perspective
    }
}
