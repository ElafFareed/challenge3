import Foundation

/// Structured response returned by the AI reflection service.
struct AIReflectionResponse: Codable, Sendable {

    var status: String
    var limitations: [String]
    var userNotice: String
    var summary: String
    var readings: [AIReading]

    // Compatibility with existing ViewModels
    var reflection: String {
        readings.first?.text
            ?? (userNotice.isEmpty ? summary : userNotice)
    }

    enum CodingKeys: String, CodingKey {
        case status
        case limitations
        case userNotice = "user_notice"
        case summary
        case readings
    }
}

// MARK: - Individual Reading

struct AIReading: Codable, Sendable {

    var text: String
    var supportingFactors: [String]
    var perspective: String

    enum CodingKeys: String, CodingKey {
        case text
        case supportingFactors = "supporting_factors"
        case perspective
    }
}

// MARK: - Backward Compatibility

extension AIReflectionResponse {

    init(reflection: String) {
        self.init(
            status: "ok",
            limitations: [],
            userNotice: "",
            summary: "",
            readings: [
                AIReading(
                    text: reflection,
                    supportingFactors: [],
                    perspective: ""
                )
            ]
        )
    }
}

// MARK: - Optional Fields

// النموذج يكتب فقط ما نعرضه، فالحقول الباقية تأخذ قيمة فارغة إذا غابت.
extension AIReflectionResponse {

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        status = try values.decode(String.self, forKey: .status)
        limitations = try values.decodeIfPresent([String].self, forKey: .limitations) ?? []
        userNotice = try values.decodeIfPresent(String.self, forKey: .userNotice) ?? ""
        summary = try values.decodeIfPresent(String.self, forKey: .summary) ?? ""
        readings = try values.decodeIfPresent([AIReading].self, forKey: .readings) ?? []
    }
}

extension AIReading {

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        text = try values.decode(String.self, forKey: .text)
        supportingFactors = try values.decodeIfPresent([String].self, forKey: .supportingFactors) ?? []
        perspective = try values.decodeIfPresent(String.self, forKey: .perspective) ?? ""
    }
}

// MARK: - Three-Part Analysis

/// التحليل كما يكتبه النموذج، ثم نعرضه نصًا واحدًا من ثلاث فقرات.
struct AIReflectionParts: Codable, Sendable {

    var parts: [String]

    var text: String { parts.joined(separator: "\n\n") }
}
