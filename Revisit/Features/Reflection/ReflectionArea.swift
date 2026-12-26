import Foundation

/// خيار «ماذا حدث؟» ومعه أيقونته من SF Symbols.
struct Situation {
    let name: String
    let icon: String
}

/// مجال الموقف، ومعه الخيارات التي تظهر في الشاشات التالية.
struct ReflectionArea {
    let name: String
    let icon: String
    let situations: [Situation]
    let people: [String]
    var peopleTitle = "من كان هناك؟"
    var wordsTitle = "ماذا قيل؟"

    // اسم الخيار اللي المستخدم يكتب فيه إجابته
    static let other = "مكان آخر"
    static let otherSituation = "موقف آخر"

    static let all = [
        ReflectionArea(
            name: "العمل",
            icon: "briefcase",
            situations: [
                Situation(name: "تغيّرت الخطة فجأة", icon: "arrow.triangle.2.circlepath"),
                Situation(name: "كلام لم أفهم المقصود منه", icon: "bubble.left"),
                Situation(name: "ملاحظة على عملي", icon: "checkmark.square"),
                Situation(name: "طلب أو مهمة جديدة", icon: "doc.text"),
                Situation(name: "مكان مزدحم أو صاخب", icon: "speaker.wave.2")
            ],
            people: ["المشرف", "زميل", "الفريق كله", "عميل", "شخص آخر"]
        ),
        ReflectionArea(
            name: "الدراسة",
            icon: "graduationcap",
            situations: [
                Situation(name: "سؤال مفاجئ في الحصة", icon: "bubble.left"),
                Situation(name: "عمل جماعي", icon: "person.2"),
                Situation(name: "ملاحظة على واجبي", icon: "checkmark.square"),
                Situation(name: "تغيّر الموعد أو الجدول", icon: "clock"),
                Situation(name: "قاعة مزدحمة أو صاخبة", icon: "speaker.wave.2")
            ],
            people: ["المعلم", "زميل دراسة", "المجموعة", "المشرف الأكاديمي", "شخص آخر"]
        ),
        ReflectionArea(
            name: "العائلة",
            icon: "house",
            situations: [
                Situation(name: "تعليق على تصرفي", icon: "bubble.left"),
                Situation(name: "تغيّرت خطة العائلة", icon: "arrow.triangle.2.circlepath"),
                Situation(name: "تجمّع عائلي كبير", icon: "person.2"),
                Situation(name: "طلبوا مني شيئًا", icon: "doc.text"),
                Situation(name: "كلام جارح أو غير مفهوم", icon: "heart")
            ],
            people: ["الأم", "الأب", "أخ أو أخت", "أحد الأقارب", "شخص آخر"]
        ),
        ReflectionArea(
            name: "الأصدقاء",
            icon: "person.2",
            situations: [
                Situation(name: "مزحة لم أفهمها", icon: "bubble.left"),
                Situation(name: "تجاهلوا رسالتي", icon: "iphone"),
                Situation(name: "دعوة أو خروج مفاجئ", icon: "clock"),
                Situation(name: "خلاف صغير", icon: "person"),
                Situation(name: "كلام عني أمام الآخرين", icon: "person.2")
            ],
            people: ["صديق مقرّب", "مجموعة أصدقاء", "صديق قديم", "زميل", "شخص آخر"]
        ),
        ReflectionArea(
            name: "مكان عام",
            icon: "mappin.and.ellipse",
            situations: [
                Situation(name: "سؤال أو طلب من غريب", icon: "person"),
                Situation(name: "طابور أو زحام", icon: "person.2"),
                Situation(name: "موظف تحدّث بسرعة", icon: "speaker.wave.2"),
                Situation(name: "نظرات أو تعليق", icon: "eye"),
                Situation(name: "تغيّر في المكان أو الدور", icon: "arrow.triangle.2.circlepath")
            ],
            people: ["شخص غريب", "موظف خدمة", "جار", "سائق أو راكب", "شخص آخر"]
        ),
        ReflectionArea(
            name: "على الجوال",
            icon: "iphone",
            situations: [
                Situation(name: "رسالة غامضة", icon: "bubble.left"),
                Situation(name: "تأخر الرد", icon: "clock"),
                Situation(name: "مكالمة مفاجئة", icon: "iphone"),
                Situation(name: "رسالة في مجموعة", icon: "person.2"),
                Situation(name: "رمز أو ردّ فعل", icon: "heart")
            ],
            people: ["صديق", "زميل", "أحد أفراد العائلة", "شخص لا أعرفه", "شخص آخر"],
            peopleTitle: "مع من كان التواصل؟",
            wordsTitle: "ماذا كُتب؟"
        ),
        ReflectionArea(
            name: other,
            icon: "ellipsis",
            situations: [
                Situation(name: "كلام لم أفهمه", icon: "bubble.left"),
                Situation(name: "تغيّر مفاجئ", icon: "arrow.triangle.2.circlepath"),
                Situation(name: "تعليق على تصرفي", icon: "person"),
                Situation(name: "مكان مزدحم أو صاخب", icon: "speaker.wave.2")
            ],
            people: ["شخص أعرفه", "مجموعة", "شخص غريب", "شخص آخر"]
        )
    ]
}
