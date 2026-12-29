import Foundation
import LiteRTLM

@MainActor
final class LocalLLMEngine {

    static let shared = LocalLLMEngine()

    // تحميل واحد مشترك، عشان النموذج ما يتحمّل مرتين
    private var loading: Task<Engine, Error>?
    private var lastRequest: Task<String, Error>?

    private init() {}

    // MARK: - Model Initialization

    /// يبدأ تحميل النموذج بدري، عشان أول رد يجي أسرع.
    /// إذا فشل التحميل نسكت، والمستخدم يشوف الخطأ وقت الطلب نفسه.
    func prepare() {
        Task { _ = try? await loadEngine() }
    }

    private func loadEngine() async throws -> Engine {

        if let loading {
            return try await loading.value
        }

        let task = Task { try await Self.makeEngine() }
        loading = task

        do {
            return try await task.value
        } catch {
            loading = nil // عشان المحاولة الجاية تحمّل من جديد
            throw error
        }
    }

    private static func makeEngine() async throws -> Engine {

        let modelURL = try ModelManager.modelURL()

        let config = try EngineConfig(
            modelPath: modelURL.path,
            backend: .cpu(),
            // يشمل السؤال والجواب معًا. 1024 ما تكفي لنص طويل
            maxNumTokens: 4096,
            cacheDir: NSTemporaryDirectory()
        )

        let newEngine = Engine(engineConfig: config)

        try await newEngine.initialize()

        return newEngine
    }

    // MARK: - Local Inference

    /// النموذج يجاوب على طلب واحد فقط في كل مرة، فكل طلب ينتظر الذي قبله.
    /// إذا طلع المستخدم من الشاشة، يتوقف طلبه.
    /// `schema` شكل JSON الذي نجبر النموذج عليه.
    func generate(
        prompt: String,
        schema: String = #"{"type": "object"}"#
    ) async throws -> String {

        let previous = lastRequest

        let request = Task {
            _ = await previous?.result
            try Task.checkCancellation()
            let engine = try await loadEngine()
            return try await Self.run(prompt, schema: schema, on: engine)
        }

        lastRequest = request

        return try await withTaskCancellationHandler {
            try await request.value
        } onCancel: {
            request.cancel()
        }
    }

    // يشتغل خارج الـ main thread عشان الشاشة ما تعلّق
    @concurrent
    private nonisolated static func run(
        _ prompt: String,
        schema: String,
        on engine: Engine
    ) async throws -> String {

        // حرارة منخفضة = كلمات أدق وأغلاط أقل.
        // seed جديد كل مرة، وإلا «إعادة صياغة» ترجّع نفس الرد.
        let sampler = try SamplerConfig(
            topK: 40,
            topP: 0.95,
            temperature: 0.3,
            seed: Int.random(in: 1...1_000_000)
        )

        let conversation = try await engine.createConversation(
            with: ConversationConfig(samplerConfig: sampler, enableResponseFormat: true)
        )
        defer { conversation.close() }

        var text = ""

        // نجبر النموذج يكتب JSON صحيح، بدون فواصل عربية أو علامات ناقصة
        let jsonOnly = try ResponseFormat.json(schema: schema)

        for try await chunk in conversation.sendMessageStream(
            Message(prompt),
            responseFormat: jsonOnly
        ) {
            text += chunk.toString
        }

        try Task.checkCancellation()
        return text
    }
}
