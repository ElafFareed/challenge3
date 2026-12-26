import Foundation
import SwiftData
import SwiftUI

/// نوع السجل، بنفس فلاتر صفحة السجل.
enum SessionKind: String, CaseIterable {
    case draft, situation, message, writing

    var title: LocalizedStringKey {
        switch self {
        case .draft: "مسودة"
        case .situation: "موقف"
        case .message: "رسالة"
        case .writing: "كتابة"
        }
    }

    var filterTitle: LocalizedStringKey {
        switch self {
        case .draft: "المسودات"
        case .situation: "المواقف"
        case .message: "الرسائل"
        case .writing: "الكتابات"
        }
    }
}

/// سجل واحد محفوظ على الجهاز. @Model يخلي SwiftData يحفظه لنا.
@Model
final class ReflectionSession {
    @Attribute(.unique) var id: UUID
    var kindName: String      // SwiftData يحفظ النوع كنص
    var text: String          // ما كتبه أو اختاره المستخدم
    var context: String       // المكان والأشخاص والمشاعر (للمواقف فقط)
    var readings: [String]    // قراءات الذكاء الاصطناعي
    var date: Date

    init(id: UUID, kind: SessionKind, text: String, context: String, readings: [String], date: Date) {
        self.id = id
        self.kindName = kind.rawValue
        self.text = text
        self.context = context
        self.readings = readings
        self.date = date
    }

    var kind: SessionKind {
        get { SessionKind(rawValue: kindName) ?? .writing }
        set { kindName = newValue.rawValue }
    }

    // العنوان في السجل هو أول سطر من الكلام
    var title: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: .newlines)
            .first ?? ""
    }
}
