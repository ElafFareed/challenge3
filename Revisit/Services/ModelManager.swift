import Foundation

enum ModelManager {

    static let modelName = "gemma-4-E2B-it"
    static let modelExtension = "litertlm"

    enum ModelError: LocalizedError {
        case modelNotFound

        var errorDescription: String? {
            switch self {
            case .modelNotFound:
                return "Gemma model was not found in the app bundle."
            }
        }
    }

    static func modelURL() throws -> URL {

        let directories: [String?] = [
            "Resources/Models",
            "Models",
            nil
        ]

        for directory in directories {
            if let url = Bundle.main.url(
                forResource: modelName,
                withExtension: modelExtension,
                subdirectory: directory
            ) {
                return url
            }
        }

        throw ModelError.modelNotFound
    }
}
