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
    ].map(normalize)

    static func needsHelp(_ text: String) -> Bool {
        let words = " " + normalize(text) + " "
        return phrases.contains { phrase in
            // تنكشف أيضًا إذا سبقتها واو أو فاء: «وما أبغى أعيش»
            ["", "و", "ف"].contains { words.contains(" " + $0 + phrase + " ") }
        }
    }

    // يوحّد أشكال الحروف، عشان «أبغى» و«ابغي» يصيرون نفس الكلمة
    private static func normalize(_ text: String) -> String {
        var result = text.applyingTransform(.stripDiacritics, reverse: false) ?? text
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
