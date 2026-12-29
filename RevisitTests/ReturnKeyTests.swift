import Testing
@testable import Revisit

struct ReturnKeyTests {
    @Test func returnIsRemovedFromText() {
        #expect(ReturnKey.textAfterReturn(old: "تمام", new: "تمام\n") == "تمام")
        // في وسط الكلام
        #expect(ReturnKey.textAfterReturn(old: "تمام سوي", new: "تمام\n سوي") == "تمام سوي")
        // مع تصحيح آخر كلمة
        #expect(ReturnKey.textAfterReturn(old: "تمم", new: "تمام\n") == "تمام")
    }

    @Test func typingAndPastingAreNotReturn() {
        #expect(ReturnKey.textAfterReturn(old: "تما", new: "تمام") == nil)
        #expect(ReturnKey.textAfterReturn(old: "", new: "وينك؟\nليش ما تردين") == nil)
        #expect(ReturnKey.textAfterReturn(old: "", new: "وينك؟\nليش ما تردين\nخلاص") == nil)
        #expect(ReturnKey.textAfterReturn(old: "تمام\n", new: "تمام") == nil)
    }
}
