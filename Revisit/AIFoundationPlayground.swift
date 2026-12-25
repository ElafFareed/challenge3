import SwiftUI
import Foundation

struct AIFoundationPlayground: View {

    // MARK: - State

    @State private var selectedTask = "Basic Test"

    @State private var userInput =
        "What is the capital of France?"

    @State private var output = ""
    @State private var isLoading = false
    @State private var inferenceDuration: Double?

    // MARK: - Local AI Services

    private let localEngine = LocalLLMEngine.shared
    private let service = LLMService()

    // MARK: - Available Tasks

    private let tasks = [
        "Basic Test",
        "Situation",
        "Regeneration",
        "Message",
        "Emotion",
        "Response"
    ]

    // MARK: - Test Examples

    private let examples: [String: String] = [

        "Basic Test":
            "What is the capital of France?",

        "Situation":
            "تغيرت الخطة فجأة وطلب مني المشرف تقديم العرض أمام الجميع.",

        "Regeneration":
            "زميلتي قاطعتني وأنا أشرح وبعدها نسيت وش كنت بقول.",

        "Message":
            "بكرا أبي أكلمك بخصوص شغلك.",

        "Emotion":
            "كنت متحمسة أطلع معهم بس يوم وصلت تضايقت من الأصوات مع إني كنت مبسوطة بشوفتهم.",

        "Response":
            "أبي أرفض الدعوة بدون ما أضطر أبرر قراري."
    ]

    // MARK: - Interface

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 20) {

                // MARK: - Header

                Text(verbatim: "AI Foundation Testing")
                    .font(.title2.bold())

                Label {

                    Text(verbatim: "Local AI — Gemma 4 E2B")

                } icon: {

                    Image(systemName: "cpu")
                }
                .font(.caption)
                .foregroundStyle(.green)

                Text(verbatim: "LiteRT-LM • CPU • Offline")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                // MARK: - Task Selection

                Picker(selection: $selectedTask) {

                    ForEach(tasks, id: \.self) { task in

                        Text(task)
                            .tag(task)
                    }

                } label: {

                    Text(verbatim: "Test Example")
                }
                .disabled(isLoading)
                .onChange(of: selectedTask) { _, newTask in

                    userInput = examples[newTask] ?? ""
                    output = ""
                    inferenceDuration = nil
                }

                // MARK: - User Input

                Text(verbatim: "User Input")
                    .font(.headline)

                TextEditor(text: $userInput)
                    .frame(height: 140)
                    .padding(8)
                    .background(.gray.opacity(0.1))
                    .clipShape(
                        RoundedRectangle(cornerRadius: 12)
                    )
                    .environment(
                        \.layoutDirection,
                        selectedTask == "Basic Test"
                            ? .leftToRight
                            : .rightToLeft
                    )
                    .disabled(isLoading)

                // MARK: - Reset Example

                Button {

                    userInput = examples[selectedTask] ?? ""
                    output = ""
                    inferenceDuration = nil

                } label: {

                    Text(verbatim: "Reset Example")
                }
                .disabled(isLoading)

                // MARK: - Run AI Task

                Button {

                    Task {

                        await runTask()
                    }

                } label: {

                    Text(
                        verbatim: isLoading
                            ? "Generating..."
                            : "Run Local Inference"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(
                    isLoading ||
                    userInput.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    ).isEmpty
                )

                // MARK: - Loading State

                if isLoading {

                    ProgressView {

                        Text(
                            verbatim:
                                "Loading model or generating response..."
                        )
                    }
                }

                // MARK: - Inference Duration

                if let duration = inferenceDuration {

                    HStack {

                        Image(systemName: "timer")

                        Text(
                            verbatim: String(
                                format: "Inference time: %.2f seconds",
                                duration
                            )
                        )
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }

                // MARK: - Output Header

                Text(
                    verbatim: selectedTask == "Basic Test"
                        ? "Raw AI Response"
                        : "JSON Response"
                )
                .font(.headline)

                // MARK: - Output Content

                Text(
                    verbatim: output.isEmpty
                        ? "No response yet"
                        : output
                )
                .font(
                    .system(
                        .body,
                        design: selectedTask == "Basic Test"
                            ? .default
                            : .monospaced
                    )
                )
                .textSelection(.enabled)
                .frame(
                    maxWidth: .infinity,
                    alignment: .leading
                )
                .padding()
                .background(.gray.opacity(0.1))
                .clipShape(
                    RoundedRectangle(cornerRadius: 12)
                )
                .environment(
                    \.layoutDirection,
                    .leftToRight
                )
            }
            .padding()
        }
        .environment(
            \.layoutDirection,
            .leftToRight
        )
    }

    // MARK: - Execute Selected AI Task

    private func runTask() async {

        guard !isLoading else { return }

        isLoading = true
        output = ""
        inferenceDuration = nil

        let start = Date()

        defer {

            isLoading = false
            inferenceDuration = Date().timeIntervalSince(start)
        }

        do {

            switch selectedTask {

            // MARK: - Basic Local Inference

            case "Basic Test":

                output = try await localEngine.generate(
                    prompt: userInput
                )

            // MARK: - Situation Reflection

            case "Situation":

                let request = AIReflectionRequest(
                    whatHappened: userInput,
                    location: "العمل",
                    people: ["المشرف", "الفريق"],
                    emotions: ["إحراج", "انزعاج"]
                )

                let result = try await service.generateReflection(
                    from: request
                )

                output = try formatJSON(result)

            // MARK: - Regeneration

            case "Regeneration":

                let request = AIReflectionRequest(
                    whatHappened: userInput,
                    location: "الدراسة",
                    people: ["زميلة"],
                    emotions: ["انزعاج"],
                    previousReadings: [
                        "ربما انزعجت لأنك لم تحصلي على فرصة كافية للتعبير."
                    ],
                    rejectedReadings: [
                        "ربما انزعجت لأنك لم تحصلي على فرصة كافية للتعبير."
                    ],
                    userFeedback:
                        "مو عشان ما خلوني أتكلم، عشان ضاعت فكرتي."
                )

                let result = try await service.generateReflection(
                    from: request
                )

                output = try formatJSON(result)

            // MARK: - Message Analysis

            case "Message":

                let request = AIMessageRequest(
                    message: userInput,
                    sender: "المشرف",
                    relationship: "العمل",
                    context: "ما قال وش الموضوع بالضبط.",
                    emotions: ["قلق"]
                )

                let result = try await service.analyzeMessage(
                    from: request
                )

                output = try formatJSON(result)

            // MARK: - Emotion Exploration

            case "Emotion":

                let request = AIEmotionRequest(
                    freeText: userInput,
                    emotions: ["فرح", "ضيق"]
                )

                let result = try await service.analyzeEmotions(
                    from: request
                )

                output = try formatJSON(result)

            // MARK: - Suggested Response

            case "Response":

                let request = AISuggestedResponseRequest(

                    originalSituation:
                        "صديقتي تبي أطلع معها اليوم وأنا تعبانة.",

                    recipient: "صديقة",

                    userIntention: userInput,

                    communicationGoal: "وضع حدود",

                    personalBoundaries: [
                        "ما أبي أبرر قراري",
                        "ما أبي أوعدها بموعد ثاني"
                    ],

                    preferredTone: "ودي ومباشر",

                    preferredLength: "قصير"
                )

                let result = try await service.generateResponse(
                    from: request
                )

                output = try formatJSON(result)

            // MARK: - Unknown Task

            default:

                output = "Unknown AI task."
            }

        } catch {

            output = "Error: \(error.localizedDescription)"
        }
    }

    // MARK: - JSON Formatting

    private func formatJSON<T: Encodable>(
        _ value: T
    ) throws -> String {

        let encoder = JSONEncoder()

        encoder.outputFormatting = [
            .prettyPrinted,
            .sortedKeys,
            .withoutEscapingSlashes
        ]

        let data = try encoder.encode(value)

        return String(
            decoding: data,
            as: UTF8.self
        )
    }
}

// MARK: - Preview

#Preview {

    AIFoundationPlayground()
}
