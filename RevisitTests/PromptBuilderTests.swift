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
}
