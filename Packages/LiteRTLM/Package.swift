// swift-tools-version: 5.9
// نسخة خفيفة من مكتبة LiteRT-LM 0.21.0 (Google، رخصة Apache 2.0).
// المستودع الأصلي ينزّل أكثر من ٢٫٥ جيجا، وهذي تنزّل ملف iOS الجاهز فقط (١٠٠ ميجا).
// للتحديث: انسخي ملفات swift/ من الإصدار الجديد، وغيّري الرابط والـ checksum.
import PackageDescription

let package = Package(
    name: "LiteRTLM",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "LiteRTLM", targets: ["LiteRTLM"])
    ],
    targets: [
        .binaryTarget(
            name: "CLiteRTLM",
            url: "https://github.com/google-ai-edge/LiteRT-LM/releases/download/v0.21.0/CLiteRTLM.xcframework.zip",
            checksum: "1bc82b9f478bd4dff4435adf8c23ebf499aa1891c44240a79476b916c7fa5ec5"
        ),
        .target(name: "LiteRTLM", dependencies: ["CLiteRTLM"], path: "Sources")
    ]
)
