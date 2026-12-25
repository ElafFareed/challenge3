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
