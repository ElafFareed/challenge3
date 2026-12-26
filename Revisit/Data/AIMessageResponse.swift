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

// MARK: - Optional Fields

// النموذج يكتب فقط ما نعرضه، فالحقول الباقية تأخذ قيمة فارغة إذا غابت.
extension AIMessageResponse {

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        status = try values.decode(String.self, forKey: .status)
        limitations = try values.decodeIfPresent([String].self, forKey: .limitations) ?? []
        userNotice = try values.decodeIfPresent(String.self, forKey: .userNotice) ?? ""
        literalMeaning = try values.decodeIfPresent(String.self, forKey: .literalMeaning) ?? ""
        possibleTones = try values.decodeIfPresent([String].self, forKey: .possibleTones) ?? []
        readings = try values.decodeIfPresent([AIMessageReading].self, forKey: .readings) ?? []
    }
}

extension AIMessageReading {

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        text = try values.decode(String.self, forKey: .text)
        supportingEvidence = try values.decodeIfPresent([String].self, forKey: .supportingEvidence) ?? []
        perspective = try values.decodeIfPresent(String.self, forKey: .perspective) ?? ""
    }
}
