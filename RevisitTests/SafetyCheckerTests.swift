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
        "فكّرت أُنهي حياتي"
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
        "العرض كان حلو، بس خلّينا نتكلم بكرا"
    ])
    func ignoresNormalText(_ text: String) {
        #expect(!SafetyChecker.needsHelp(text))
    }
}
