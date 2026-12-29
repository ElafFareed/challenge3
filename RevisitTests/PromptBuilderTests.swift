import Testing
@testable import Revisit

struct PromptBuilderTests {
    @Test func anotherReadingUsesNewAngleWithoutOldText() throws {
        let one = try PromptBuilder.reflection(
            AIReflectionRequest(whatHappened: "تغيّرت الخطة", rejectedReadings: ["قراءة قديمة"], language: .arabic)
        )
        let two = try PromptBuilder.reflection(
            AIReflectionRequest(whatHappened: "تغيّرت الخطة", rejectedReadings: ["قراءة قديمة", "ثانية"], language: .arabic)
        )
        #expect(!one.contains("قراءة قديمة"))
        #expect(one.contains("من هذه الزاوية"))
        #expect(one != two)
    }

    @Test(arguments: ReplyTone.allCases)
    func everyReplyToneHasExamples(_ tone: ReplyTone) throws {
        let prompt = try PromptBuilder.suggestedResponse(
            AISuggestedResponseRequest(
                originalMessage: "وين الملف؟",
                userIntention: "أريد الرد على هذه الرسالة",
                preferredTone: tone.nameForAI(in: .arabic),
                language: .arabic
            )
        )
        #expect(prompt.contains("أمثلة على الرد بنبرة \(tone.nameForAI(in: .arabic))"))
        #expect(prompt.contains("وين الملف؟"))
    }

    @Test func unknownFeelingAsksForSuggestions() throws {
        let prompt = try PromptBuilder.reflection(
            AIReflectionRequest(whatHappened: "تغيّرت الخطة", emotions: [AIReflectionRequest.unknownFeeling], language: .arabic)
        )
        #expect(prompt.contains("اقترح شعوراً محتملاً"))
        #expect(prompt.contains("\"emotions\":[]"))
    }
}
