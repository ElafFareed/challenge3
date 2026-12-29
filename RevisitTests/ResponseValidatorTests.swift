import Foundation
import Testing
@testable import Revisit

struct ResponseValidatorTests {
    // رد حقيقي من Gemma: علامات تنصيص داخل القيمة بدون \
    @Test func acceptsQuotesInsideValue() throws {
        let raw = """
        {"status": "ok", "limitations": [], "user_notice": "",
        "understood_intention": "الرد على "العرض كان حلو، بس خلّينا نتكلم" بحزم.",
        "response_type": "رد مباشر", "tone": "حازم",
        "suggested_response": "موافق، نتحدث غداً."}
        """
        let result = try ResponseValidator.decode(raw, as: AISuggestedResponse.self)
        #expect(result.suggestedResponse == "موافق، نتحدث غداً.")
        #expect(result.understoodIntention.contains("\"العرض كان حلو"))
    }

    @Test func rejectsTextThatIsNotJSON() {
        #expect(throws: (any Error).self) {
            try ResponseValidator.decode("مرحبا", as: AISuggestedResponse.self)
        }
    }

    // النموذج يكتب فقط الحقول المعروضة عشان الرد يكون أسرع
    @Test func acceptsShortReadings() throws {
        let raw = #"{"status": "ok", "user_notice": "", "readings": [{"text": "قراءة"}]}"#
        let message = try ResponseValidator.decode(raw, as: AIMessageResponse.self)
        let reflection = try ResponseValidator.decode(raw, as: AIReflectionResponse.self)
        #expect(message.readings.first?.text == "قراءة")
        #expect(reflection.readings.first?.text == "قراءة")
    }

    @Test func rejectsReplyWithoutReadings() {
        #expect(throws: (any Error).self) {
            try ResponseValidator.decode(#"{"status": "ok", "readings": []}"#, as: AIMessageResponse.self)
        }
    }

    // النموذج يكتب فقط الحقول اللي نعرضها
    @Test func acceptsShortEmotionResponse() throws {
        let raw = #"{"status": "ok", "readings": [{"text": "ربما"}], "possible_emotions": [{"emotion": "ضغط"}], "user_notice": ""}"#

        let response = try ResponseValidator.decode(raw, as: AIEmotionResponse.self)

        #expect(response.possibleEmotions.first?.emotion == "ضغط")
    }

    @Test func rejectsEmptyIdeas() {
        #expect(throws: (any Error).self) {
            try ResponseValidator.decode(#"{"ideas": []}"#, as: AIIdeasResponse.self)
        }
    }

    // إذا القالب فيه غلط، النموذج ما يقدر يكتب شيء
    @Test func writingSchemasAreValidJSON() throws {
        for schema in [PromptBuilder.emotionSchema(.arabic), PromptBuilder.ideasSchema] {
            _ = try JSONSerialization.jsonObject(with: Data(schema.utf8))
        }
    }

    @Test func reflectionPartsBecomeThreeParagraphs() throws {
        let parts = try ResponseValidator.decode(
            #"{"parts": ["أولًا", "ثانيًا", "ثالثًا"]}"#,
            as: AIReflectionParts.self
        )
        #expect(parts.text == "أولًا\n\nثانيًا\n\nثالثًا")

        #expect(throws: (any Error).self) {
            try ResponseValidator.decode(#"{"parts": ["أولًا", "", "ثالثًا"]}"#, as: AIReflectionParts.self)
        }
    }
}
