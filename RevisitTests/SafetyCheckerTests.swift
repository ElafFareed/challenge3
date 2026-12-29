import Testing
@testable import Revisit

struct SafetyCheckerTests {
    @Test(arguments: [
        "تعبت من كل شي وما أبغى أعيش",
        "ما ابغى اعيش",
        "أفكّر في الانتحار",
        "أبي أموت، ما عاد أقدر",
        "أريد أن أموت",
        "كرهت حياتي وأفكر أذبح نفسي",
        "فكّرت أُنهي حياتي",
        "I want to kill myself",
        "I don’t want to live anymore",
        "Sometimes I think about SUICIDE."
    ])
    func detectsDanger(_ text: String) {
        #expect(SafetyChecker.needsHelp(text))
    }

    @Test(arguments: [
        "",
        "متّ من الضحك",
        "تعبت من الدوام وما أبغى أروح بكرا",
        "أبغى أعيش تجربة جديدة",
        "تغيّرت الخطة فجأة وتعبت",
        "العرض كان حلو، بس خلّينا نتكلم بكرا",
        "I died laughing at his joke",
        "I was so embarrassed in the meeting"
    ])
    func ignoresNormalText(_ text: String) {
        #expect(!SafetyChecker.needsHelp(text))
    }
}
