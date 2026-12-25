import Foundation
import XCTest
@testable import Revisit

final class AIDataModelTests: XCTestCase {

    // MARK: - Request Encoding

    func testReflectionRequestEncoding() throws {

        let request = AIReflectionRequest(
            whatHappened: "تغيرت الخطة فجأة",
            location: "العمل",
            spokenWords: "قدمي العرض الآن"
        )

        let data = try JSONEncoder().encode(request)

        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: data)
                as? [String: Any]
        )

        XCTAssertEqual(
            json["situation"] as? String,
            "تغيرت الخطة فجأة"
        )

        XCTAssertEqual(
            json["spoken_words"] as? String,
            "قدمي العرض الآن"
        )

        XCTAssertNil(json["whatHappened"])
    }

    func testMessageRequestEncoding() throws {

        let request = AIMessageRequest(
            message: "خلاص على راحتك.",
            unclearParts: ["على راحتك"]
        )

        let data = try JSONEncoder().encode(request)

        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: data)
                as? [String: Any]
        )

        XCTAssertEqual(
            json["unclear_parts"] as? [String],
            ["على راحتك"]
        )
    }

    func testEmotionRequestEncoding() throws {

        let request = AIEmotionRequest(
            freeText: "ما أعرف وش حسيت.",
            physicalSensations: ["شد في البطن"]
        )

        let data = try JSONEncoder().encode(request)

        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: data)
                as? [String: Any]
        )

        XCTAssertEqual(
            json["free_text"] as? String,
            "ما أعرف وش حسيت."
        )

        XCTAssertEqual(
            json["physical_sensations"] as? [String],
            ["شد في البطن"]
        )
    }

    func testSuggestedResponseRequestEncoding() throws {

        let request = AISuggestedResponseRequest(
            userIntention: "أبي أطلب توضيح.",
            preferredTone: "مهني"
        )

        let data = try JSONEncoder().encode(request)

        let json = try XCTUnwrap(
            JSONSerialization.jsonObject(with: data)
                as? [String: Any]
        )

        XCTAssertEqual(
            json["user_intention"] as? String,
            "أبي أطلب توضيح."
        )

        XCTAssertEqual(
            json["preferred_tone"] as? String,
            "مهني"
        )
    }

    // MARK: - Response Decoding

    func testReflectionResponseDecoding() throws {

        let json = """
        {
            "status": "ok",
            "limitations": [],
            "user_notice": "",
            "summary": "تغيرت الخطة فجأة",
            "readings": [
                {
                    "text": "قد يكون التغيير سببًا للانزعاج.",
                    "supporting_factors": ["تغيير الخطة"],
                    "perspective": "التوقعات"
                }
            ]
        }
        """

        let result = try JSONDecoder().decode(
            AIReflectionResponse.self,
            from: Data(json.utf8)
        )

        XCTAssertEqual(result.status, "ok")
        XCTAssertEqual(result.readings.count, 1)

        XCTAssertEqual(
            result.readings.first?.supportingFactors,
            ["تغيير الخطة"]
        )
    }
}
