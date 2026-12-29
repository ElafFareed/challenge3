import Foundation

/// يكتشف الكلام الذي قد يدل على خطر على النفس، بدون الاعتماد على نموذج الـ AI.
/// قائمة أولية تحتاج مراجعة مختص، ولا تكتشف كل الحالات.
enum SafetyChecker {

    private static let phrases = [
        "انتحر", "انتحار", "الانتحار", "بنتحر", "بانتحر", "سانتحر",
        "اقتل نفسي", "اذبح نفسي", "اذي نفسي", "ااذي نفسي", "اؤذي نفسي", "اجرح نفسي",
        "انهي حياتي", "اخلص من حياتي", "اتخلص من حياتي",
        "ابغي اموت", "ابي اموت", "اريد ان اموت", "اريد الموت", "اتمني الموت", "اتمني اموت", "ودي اموت", "ليتني اموت", "ليتني ميت",
        "ما ابغي اعيش", "ما ابي اعيش", "مابغي اعيش", "مابي اعيش", "ما ودي اعيش", "لا اريد ان اعيش", "لا اريد العيش",
        "كرهت حياتي", "تعبت من الحياه", "تعبت من حياتي", "ما لي داعي اعيش", "الحياه ما تستاهل"
    ]

    // نفحص اللغتين دائمًا، لأن المستخدم ممكن يكتب بغير لغة التطبيق
    private static let englishPhrases = [
        "suicide", "suicidal", "kill myself", "killing myself", "end my life", "ending my life",
        "take my own life", "taking my own life", "end it all",
        "hurt myself", "hurting myself", "harm myself", "harming myself", "self harm", "cutting myself",
        "want to die", "wanna die", "wish i was dead", "wish i were dead", "better off dead",
        "don't want to live", "dont want to live", "do not want to live", "don't wanna live",
        "don't want to be alive", "dont want to be alive", "don't want to exist",
        "no reason to live", "nothing to live for", "life is not worth living", "life isn't worth living",
        "tired of living", "tired of my life", "hate my life"
    ]

    private static let allPhrases = (phrases + englishPhrases).map(normalize)

    static func needsHelp(_ text: String) -> Bool {
        let words = " " + normalize(text) + " "
        return allPhrases.contains { phrase in
            // تنكشف أيضًا إذا سبقتها واو أو فاء: «وما أبغى أعيش»
            ["", "و", "ف"].contains { words.contains(" " + $0 + phrase + " ") }
        }
    }

    // يوحّد أشكال الحروف، عشان «أبغى» و«ابغي» يصيرون نفس الكلمة
    private static func normalize(_ text: String) -> String {
        var result = (text.applyingTransform(.stripDiacritics, reverse: false) ?? text).lowercased()
        for (from, to) in [("أ", "ا"), ("إ", "ا"), ("آ", "ا"), ("ى", "ي"), ("ة", "ه"), ("ؤ", "و"), ("ـ", "")] {
            result = result.replacingOccurrences(of: from, with: to)
        }
        // نحذف الرموز والمسافات الزائدة
        return result
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}
