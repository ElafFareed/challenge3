import Foundation

/// ما يُرسل إلى الخادم. TODO: طابقيه مع صيغة JSON في اختبارات ALLaM.
struct AIReflectionRequest: Codable {
    var whatHappened: String
    var people: [String] = []
    var emotions: [String] = []
    var bodySensations: [String] = []
}
