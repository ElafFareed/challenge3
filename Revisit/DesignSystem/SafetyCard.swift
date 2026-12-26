import SwiftUI

/// بطاقة تظهر بدل التحليل إذا كان الكلام فيه خطر على النفس.
struct SafetyCard: View {
    @Environment(\.appTheme) private var theme
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.m) {
            Label("السلامة أهم من التحليل", systemImage: "heart")
                .appText(.cardTitle)
            Text("يبدو أن الكلام عن إيذاء النفس. هذا التطبيق لا يستطيع المساعدة هنا، لكن يوجد من يستطيع. تواصل الآن مع شخص تثق به، أو اتصل بأحد هذه الأرقام.")
                .appText(.body)
            PrimaryButton("خطر الآن: الإسعاف 997", icon: "phone", kind: .danger) { call("997") }
            PrimaryButton("استشارة صحية: 937", icon: "phone", kind: .secondary) { call("937") }
        }
        .appCard()
        .onAppear {
            // ننزّل الكيبورد عشان البطاقة تبان كاملة
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }

    private func call(_ number: String) {
        if let url = URL(string: "tel:\(number)") { openURL(url) }
    }
}

#Preview {
    SafetyCard()
        .padding()
        .environment(\.layoutDirection, .rightToLeft)
}
