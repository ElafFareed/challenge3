import Foundation
import LiteRTLM

@MainActor
final class LocalLLMEngine {

    static let shared = LocalLLMEngine()

    private var engine: Engine?
    private var isGenerating = false

    private init() {}

    enum EngineError: LocalizedError {
        case busy

        var errorDescription: String? {
            "The model is currently generating a response."
        }
    }

    // MARK: - Model Initialization

    private func loadEngine() async throws -> Engine {

        if let engine {
            return engine
        }

        let modelURL = try ModelManager.modelURL()

        let config = try EngineConfig(
            modelPath: modelURL.path,
            backend: .cpu(),
            maxNumTokens: 1024,
            cacheDir: NSTemporaryDirectory()
        )

        let newEngine = Engine(engineConfig: config)

        try await newEngine.initialize()

        self.engine = newEngine

        return newEngine
    }

    // MARK: - Local Inference

    func generate(prompt: String) async throws -> String {

        guard !isGenerating else {
            throw EngineError.busy
        }

        isGenerating = true

        defer {
            isGenerating = false
        }

        let engine = try await loadEngine()

        let conversation = try await engine.createConversation()

        let response = try await conversation.sendMessage(
            Message(prompt)
        )

        return response.toString
    }
}
