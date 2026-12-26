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
}
