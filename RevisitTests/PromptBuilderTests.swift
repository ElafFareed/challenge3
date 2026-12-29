import Testing
@testable import Revisit

struct PromptBuilderTests {
    @Test func anotherReadingUsesNewAngleWithoutOldText() throws {
        let one = try PromptBuilder.reflection(
            AIReflectionRequest(whatHappened: "تغيّرت الخطة", rejectedReadings: ["قراءة قديمة"])
        )
        let two = try PromptBuilder.reflection(
            AIReflectionRequest(whatHappened: "تغيّرت الخطة", rejectedReadings: ["قراءة قديمة", "ثانية"])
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
                preferredTone: tone.nameForAI
            )
        )
        #expect(prompt.contains("أمثلة على الرد بنبرة \(tone.nameForAI)"))
        #expect(prompt.contains("وين الملف؟"))
    }

    @Test func unknownFeelingAsksForSuggestions() throws {
        let prompt = try PromptBuilder.reflection(
            AIReflectionRequest(whatHappened: "تغيّرت الخطة", emotions: [AIReflectionRequest.unknownFeeling])
        )
        #expect(prompt.contains("شعوراً محتملاً واحداً"))
        #expect(prompt.contains("\"emotions\":[]"))
    }
}
