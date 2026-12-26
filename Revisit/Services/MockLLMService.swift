import Foundation

/// Simulates AI responses without making network requests.
/// Used for SwiftUI previews, development and automated tests.
struct MockLLMService: LLMServiceProtocol {

    // MARK: - Configuration

    var response = AIReflectionResponse(
        status: "ok",
        limitations: [
            "لا يمكن تحديد نوايا الآخرين من المعلومات المتاحة."
        ],
        userNotice: "",
        summary: "واجه المستخدم موقفًا اجتماعيًا غير متوقع.",
        readings: [
            AIReading(
                text: "ربما ساهم التغيير المفاجئ في شعورك بعدم الارتياح.",
                supportingFactors: [
                    "حدوث تغيير غير متوقع"
                ],
                perspective: "التوقعات والاستعداد"
            ),
            AIReading(
                text: "قد يكون وجود الآخرين أثناء الموقف ساهم في زيادة شعورك بالضغط.",
                supportingFactors: [
                    "السياق الاجتماعي"
                ],
                perspective: "التفاعل الاجتماعي"
            )
        ]
    )

    var delay: Duration = .milliseconds(300)

    // MARK: - Regeneration Response

    var regenerationResponse = AIReflectionResponse(
        status: "ok",
        limitations: [
            "قد لا تكون المعلومات الحالية كافية لفهم التجربة بالكامل."
        ],
        userNotice: "هذه قراءة بديلة محتملة.",
        summary: "تمت إعادة استكشاف الموقف.",
        readings: [
            AIReading(
                text: "ربما كان احتياجك إلى وقت إضافي لاستيعاب الموقف أحد العوامل المؤثرة.",
                supportingFactors: [
                    "الوقت المتاح لمعالجة الموقف"
                ],
                perspective: "معالجة الموقف"
            )
        ]
    )

    // MARK: - Situation Reflection

    func generateReflection(
        from request: AIReflectionRequest
    ) async throws -> AIReflectionResponse {

        try await Task.sleep(for: delay)

        if request.rejectedReadings?.isEmpty == false {
            return regenerationResponse
        }

        return response
    }
}

// MARK: - Complete AI Service

extension MockLLMService: RevisitAIServiceProtocol {

    // MARK: - Message Analysis

    func analyzeMessage(
        from request: AIMessageRequest
    ) async throws -> AIMessageResponse {

        try await Task.sleep(for: delay)

        return AIMessageResponse(
            status: "ok",
            limitations: [
                "لا يمكن معرفة نية المرسل بشكل مؤكد."
            ],
            userNotice: "",
            literalMeaning: "يرغب المرسل في مناقشة موضوع معك.",
            possibleTones: [
                "محايدة",
                "مهنية"
            ],
            readings: [
                AIMessageReading(
                    text: "قد تكون الرسالة متعلقة بمتابعة موضوع قائم.",
                    supportingEvidence: [
                        "طلب مناقشة الموضوع"
                    ],
                    perspective: "تواصل مهني"
                )
            ]
        )
    }

    // MARK: - Emotion Analysis

    func analyzeEmotions(
        from request: AIEmotionRequest
    ) async throws -> AIEmotionResponse {

        try await Task.sleep(for: delay)

        return AIEmotionResponse(
            status: "ok",
            limitations: [
                "لا يمكن تحديد المشاعر بشكل قطعي."
            ],
            userNotice: "",
            summary: "يصف المستخدم تجربة تحمل مشاعر مختلفة.",
            reportedEmotions: request.emotions,
            possibleEmotions: [
                AIPossibleEmotion(
                    emotion: "ارتباك",
                    supportingFactors: [
                        "عدم وضوح التجربة"
                    ]
                )
            ],
            reportedPhysicalSensations: request.physicalSensations,
            relatedFactors: [
                "السياق المحيط بالموقف"
            ],
            possibleNeeds: [
                "وقت إضافي لفهم ما حدث"
            ],
            readings: [
                AIReading(
                    text: "قد تحتاج إلى وقت إضافي لاستيعاب التجربة.",
                    supportingFactors: [
                        "عدم وضوح المشاعر"
                    ],
                    perspective: "معالجة التجربة"
                ),
                AIReading(
                    text: "ربما كان الأصعب هو عدم وجود وقت للتحضير.",
                    supportingFactors: [],
                    perspective: "الوقت"
                )
            ]
        )
    }

    // MARK: - Practical Ideas

    func suggestIdeas(
        from request: AIIdeasRequest
    ) async throws -> AIIdeasResponse {

        try await Task.sleep(for: delay)

        return AIIdeasResponse(ideas: [
            "اطلب دقيقة لترتيب أفكارك قبل أن تعرض.",
            "دوّن ثلاث نقاط رئيسية لأي عرض مفاجئ.",
            "اطلب أن تُخبَر بالتغييرات مسبقًا."
        ])
    }

    // MARK: - Suggested Response Generation

    func generateResponse(
        from request: AISuggestedResponseRequest
    ) async throws -> AISuggestedResponse {

        try await Task.sleep(for: delay)

        return AISuggestedResponse(
            status: "ok",
            limitations: [],
            userNotice: "",
            understoodIntention: request.userIntention,
            responseType: "reply",
            tone: request.preferredTone ?? "واضح وطبيعي",
            suggestedResponse:
                "ممكن توضح لي أكثر وش تقصد؟"
        )
    }
}
