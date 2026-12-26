import Foundation

/// يختار خدمة الـ AI: النموذج الحقيقي إذا كان ملفه موجودًا، وإلا الخدمة الوهمية.
@MainActor
enum AIService {
    static func make() -> RevisitAIServiceProtocol {
        #if DEBUG
        // وقت التطوير فقط: من ليس عنده ملف النموذج يقدر يكمل شغله
        guard (try? ModelManager.modelURL()) != nil else {
            print("🤖 AI: الخدمة الوهمية (ملف النموذج غير موجود)")
            return MockLLMService()
        }
        #endif
        print("🤖 AI: النموذج الحقيقي")
        return LLMService()
    }
}
