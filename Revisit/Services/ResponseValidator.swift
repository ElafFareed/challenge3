import Foundation

enum ResponseValidator {

    // MARK: - Validation Errors

    enum ValidationError: LocalizedError {

        case emptyResponse
        case invalidJSON
        case decodingFailed(Error)
        case invalidStatus(String)
        case missingRequiredContent(String)

        var errorDescription: String? {

            switch self {

            case .emptyResponse:
                return "The model returned an empty response."

            case .invalidJSON:
                return "The model did not return a valid JSON object."

            case .decodingFailed(let error):
                return "Unable to decode AI response: \(error)"

            case .invalidStatus(let status):
                return "Invalid AI response status: \(status)"

            case .missingRequiredContent(let field):
                return "Missing required AI response content: \(field)"
            }
        }
    }

    // MARK: - Decode and Validate

    static func decode<T: Decodable>(
        _ rawResponse: String,
        as type: T.Type
    ) throws -> T {

        let cleanedResponse = try clean(rawResponse)

        var data = Data(cleanedResponse.utf8)

        // Small models sometimes put quotes inside a value without escaping them.

        if (try? JSONSerialization.jsonObject(with: data)) == nil {
            data = Data(escapeInnerQuotes(cleanedResponse).utf8)
        }

        // Ensure the response is a JSON object.

        guard
            let object = try? JSONSerialization.jsonObject(
                with: data
            ),
            object is [String: Any]
        else {
            throw ValidationError.invalidJSON
        }

        // Decode into the expected Swift data model.

        let result: T

        do {

            result = try JSONDecoder().decode(
                type,
                from: data
            )

        } catch {

            throw ValidationError.decodingFailed(error)
        }

        // Validate the decoded content.

        try validate(result)

        return result
    }

    // MARK: - Clean Model Output

    private static func clean(
        _ rawResponse: String
    ) throws -> String {

        var text = rawResponse.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !text.isEmpty else {
            throw ValidationError.emptyResponse
        }

        // Handle JSON enclosed in Markdown code fences.

        if text.hasPrefix("```") {

            let lines = text.components(
                separatedBy: .newlines
            )

            let opening = lines.first?
                .trimmingCharacters(in: .whitespaces)
                .lowercased()

            let closing = lines.last?
                .trimmingCharacters(in: .whitespaces)

            guard
                lines.count >= 3,
                opening == "```json" || opening == "```",
                closing == "```"
            else {
                throw ValidationError.invalidJSON
            }

            text = lines
                .dropFirst()
                .dropLast()
                .joined(separator: "\n")
                .trimmingCharacters(
                    in: .whitespacesAndNewlines
                )
        }

        guard
            text.hasPrefix("{"),
            text.hasSuffix("}")
        else {
            throw ValidationError.invalidJSON
        }

        return text
    }

    // MARK: - Repair Inner Quotes

    /// A quote closes a value only when followed by , : } ] or the end.
    /// Any other quote inside a value belongs to the text, so it is escaped.
    private static func escapeInnerQuotes(
        _ text: String
    ) -> String {

        let characters = Array(text)
        var result = ""
        var insideValue = false
        var isEscaped = false

        for (index, character) in characters.enumerated() {

            if character == "\"", !isEscaped {

                if insideValue {

                    let next = characters[(index + 1)...]
                        .first { !$0.isWhitespace }

                    if next == nil || ",:}]".contains(next!) {
                        insideValue = false
                    } else {
                        result.append("\\")
                    }

                } else {
                    insideValue = true
                }
            }

            isEscaped = character == "\\" && !isEscaped
            result.append(character)
        }

        return result
    }

    // MARK: - Content Validation

    private static func validate<T>(
        _ response: T
    ) throws {

        switch response {

        // MARK: - Reflection

        case let result as AIReflectionResponse:

            try validateStatus(
                result.status,
                notice: result.userNotice
            )

            if result.status == "ok" {

                guard !result.readings.isEmpty else {
                    throw ValidationError
                        .missingRequiredContent("readings")
                }

                for reading in result.readings {

                    try requireText(
                        reading.text,
                        field: "readings.text"
                    )
                }
            }

        case let result as AIReflectionParts:

            guard !result.parts.isEmpty else {
                throw ValidationError
                    .missingRequiredContent("parts")
            }

            for part in result.parts {

                try requireText(
                    part,
                    field: "parts"
                )
            }

        // MARK: - Message Analysis

        case let result as AIMessageResponse:

            try validateStatus(
                result.status,
                notice: result.userNotice
            )

            if result.status == "ok" {

                guard !result.readings.isEmpty else {
                    throw ValidationError
                        .missingRequiredContent("readings")
                }

                for reading in result.readings {

                    try requireText(
                        reading.text,
                        field: "readings.text"
                    )
                }
            }

        // MARK: - Emotion Exploration

        case let result as AIEmotionResponse:

            try validateStatus(
                result.status,
                notice: result.userNotice
            )

            if result.status == "ok" {

                guard !result.readings.isEmpty else {
                    throw ValidationError
                        .missingRequiredContent("readings")
                }

                for emotion in result.possibleEmotions {

                    try requireText(
                        emotion.emotion,
                        field: "possible_emotions.emotion"
                    )
                }

                for reading in result.readings {

                    try requireText(
                        reading.text,
                        field: "readings.text"
                    )
                }
            }

        // MARK: - Practical Ideas

        case let result as AIIdeasResponse:

            guard !result.ideas.isEmpty else {
                throw ValidationError
                    .missingRequiredContent("ideas")
            }

            for idea in result.ideas {

                try requireText(
                    idea,
                    field: "ideas"
                )
            }

        // MARK: - Suggested Response

        case let result as AISuggestedResponse:

            try validateStatus(
                result.status,
                notice: result.userNotice
            )

            if result.status == "ok" {

                try requireText(
                    result.suggestedResponse,
                    field: "suggested_response"
                )
            }

        default:
            break
        }
    }

    // MARK: - Shared Validation

    private static func validateStatus(
        _ status: String,
        notice: String
    ) throws {

        guard
            status == "ok" ||
            status == "insufficient_context"
        else {
            throw ValidationError.invalidStatus(status)
        }

        if status == "insufficient_context" {

            try requireText(
                notice,
                field: "user_notice"
            )
        }
    }

    private static func requireText(
        _ text: String,
        field: String
    ) throws {

        guard !text.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty else {

            throw ValidationError
                .missingRequiredContent(field)
        }
    }
}
