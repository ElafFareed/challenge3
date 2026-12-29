import Foundation
import Testing
@testable import Revisit

struct AppLanguageTests {

    // MARK: - الترجمة

    @Test func everyOptionHasEnglishText() {
        for area in ReflectionArea.all {
            let names = [area.name, area.peopleTitle, area.wordsTitle] + area.people + area.situations.map(\.name)
            for name in names {
                #expect(AppLanguage.english.text(name) != name, "بدون ترجمة: \(name)")
                #expect(AppLanguage.arabic.text(name) == name)
            }
        }
    }

    @Test func languageIsDetectedFromText() {
        #expect(AppLanguage.of("ok تمام") == .arabic)
        #expect(AppLanguage.of("Where are you?") == .english)
        #expect(AppLanguage.of("👍") == .current)
    }

    @MainActor @Test func englishDateText() {
        let now = Date.now
        #expect(HistoryViewModel.dateText(now, now: now, language: .english) == "Today")
    }

    // MARK: - تعليمات الـ AI بالإنجليزي

    @Test(arguments: ReplyTone.allCases)
    func everyToneHasEnglishExamples(_ tone: ReplyTone) throws {
        let name = tone.nameForAI(in: .english)
        let prompt = try PromptBuilder.suggestedResponse(
            AISuggestedResponseRequest(
                originalMessage: "Where is the file?",
                userIntention: "I want to reply to this message",
                preferredTone: name,
                language: .english
            )
        )
        #expect(prompt.contains("Examples of a \(name) reply"))
        #expect(!hasArabic(prompt))
    }

    @Test func englishPromptsHaveNoArabic() throws {
        let prompts = try [
            PromptBuilder.message(AIMessageRequest(message: "Fine.", language: .english)),
            PromptBuilder.emotion(AIEmotionRequest(freeText: "The plan changed", language: .english)),
            PromptBuilder.ideas(AIIdeasRequest(freeText: "The plan changed", reading: "Maybe", language: .english)),
            PromptBuilder.reflection(AIReflectionRequest(
                whatHappened: "The plan changed", emotions: [AIReflectionRequest.unknownFeeling], language: .english
            )),
            PromptBuilder.emotionSchema(.english)
        ]
        for prompt in prompts { #expect(!hasArabic(prompt)) }
    }

    private func hasArabic(_ text: String) -> Bool {
        text.contains { ("\u{0600}"..."\u{06FF}").contains($0) }
    }
}
