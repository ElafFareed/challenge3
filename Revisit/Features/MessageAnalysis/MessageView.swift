import SwiftUI

/// «رسالة أريد فهمها»: شاشة واحدة بعدة حالات، كما في البروتوتايب.
struct MessageView: View {
    enum Phase { case empty, filled, read, reply }
    @State private var phase: Phase = .empty

    var body: some View {
        // TODO: استبدلي هذا بتصميم الشاشة من Sketch (PasteB و filled و read و reply).
        VStack(spacing: 16) {
            Text("رسالة أريد فهمها").font(.revisitTitle)
            switch phase {
            case .empty:  Button("ألصق الرسالة") { phase = .filled }
            case .filled: Button("اقرأ الرسالة") { phase = .read }
            case .read:   Button("اقتراح الرد") { phase = .reply }
            case .reply:  Text("الرد المقترح يظهر هنا").font(.revisitBody)
            }
        }
        .buttonStyle(.borderedProminent)
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.revisitBackground)
    }
}

#Preview {
    NavigationStack { MessageView() }
        .environment(AppRouter())
}
