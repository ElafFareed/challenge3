import XCTest
@testable import Revisit

final class LLMServiceTests: XCTestCase {

    // MARK: - Situation Reflection

    func testGenerateReflection() async throws {

        let service = MockLLMService(delay: .zero)

        let request = AIReflectionRequest(
            whatHappened: "تغيرت الخطة فجأة",
            location: "العمل",
            emotions: ["انزعاج"]
        )

        let result = try await service.generateReflection(
            from: request
        )

        XCTAssertEqual(result.status, "ok")
        XCTAssertFalse(result.readings.isEmpty)
        XCTAssertEqual(result.readings.count, 2)
    }

    // MARK: - Regeneration

    func testReflectionRegeneration() async throws {

        let service = MockLLMService(delay: .zero)

        let request = AIReflectionRequest(
            whatHappened: "زميلتي قاطعتني",
            rejectedReadings: [
                "التفسير السابق"
            ],
            userFeedback: "ما يناسبني"
        )

        let result = try await service.generateReflection(
            from: request
        )

        XCTAssertEqual(
            result.readings.first?.text,
            service.regenerationResponse.readings.first?.text
        )
    }

    // MARK: - Message Analysis

    func testAnalyzeMessage() async throws {

        let service = MockLLMService(delay: .zero)

        let request = AIMessageRequest(
            message: "بكرا أبي أكلمك بخصوص شغلك."
        )

        let result = try await service.analyzeMessage(
            from: request
        )

        XCTAssertEqual(result.status, "ok")
        XCTAssertFalse(result.literalMeaning.isEmpty)
        XCTAssertFalse(result.readings.isEmpty)
    }

    // MARK: - Emotion Analysis

    func testAnalyzeEmotions() async throws {

        let service = MockLLMService(delay: .zero)

        let request = AIEmotionRequest(
            freeText: "كنت مبسوطة ومتضايقة بنفس الوقت.",
            emotions: ["فرح", "ضيق"]
        )

        let result = try await service.analyzeEmotions(
            from: request
        )

        XCTAssertEqual(result.status, "ok")
        XCTAssertEqual(
            result.reportedEmotions,
            request.emotions
        )
        XCTAssertFalse(result.possibleEmotions.isEmpty)
    }

    // MARK: - Response Generation

    func testGenerateResponse() async throws {

        let service = MockLLMService(delay: .zero)

        let request = AISuggestedResponseRequest(
            originalMessage: "بكرا أبي أكلمك.",
            userIntention: "أبي أعرف وش الموضوع.",
            preferredTone: "مهني"
        )

        let result = try await service.generateResponse(
            from: request
        )

        XCTAssertEqual(result.status, "ok")
        XCTAssertEqual(
            result.understoodIntention,
            request.userIntention
        )
        XCTAssertEqual(result.tone, "مهني")
        XCTAssertFalse(result.suggestedResponse.isEmpty)
    }
}
