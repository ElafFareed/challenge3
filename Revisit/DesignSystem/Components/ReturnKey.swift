import SwiftUI

extension View {
    /// زر return في الكيبورد يصير «تم» ويخفي الكيبورد، بدل ما ينزل سطر جديد.
    func returnKeyHidesKeyboard(text: Binding<String>) -> some View {
        submitLabel(.done)
            .onChange(of: text.wrappedValue) { old, new in
                guard let result = ReturnKey.textAfterReturn(old: old, new: new) else { return }
                text.wrappedValue = result
                // بعد ما تتحدّث الخانة، وإلا يبقى مكان السطر المحذوف فاضي
                Task { UIApplication.shared.hideKeyboard() }
            }
    }
}

extension UIApplication {
    func hideKeyboard() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

/// الخانة اللي تكبر مع الكلام تكتب سطر جديد عند الضغط على return، فنكتشفه ونشيله.
enum ReturnKey {
    /// النص بدون السطر الجديد، أو nil إذا المستخدم ما ضغط return.
    /// الرسالة الملصوقة من عدة أسطر تبقى مثل ما هي.
    static func textAfterReturn(old: String, new: String) -> String? {
        let addedLines = new.count(where: \.isNewline) - old.count(where: \.isNewline)
        guard addedLines == 1 else { return nil }

        // return في آخر الكلام. التصحيح التلقائي ممكن يغيّر آخر كلمة معه
        if new.last?.isNewline == true { return String(new.dropLast()) }
        // return في وسط الكلام
        return new.count == old.count + 1 ? old : nil
    }
}
