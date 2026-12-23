from typing import Literal
from pydantic import BaseModel, ConfigDict, Field


# ==================================================
# Base Models
# ==================================================

class AIModel(BaseModel):
    model_config = ConfigDict(extra="forbid")


class AIResponseBase(AIModel):
    status: Literal[
        "ok",
        "insufficient_information",
        "safety_support"
    ]
    limitations: list[str]
    user_notice: str


class AIReading(AIModel):
    text: str
    supporting_factors: list[str]
    perspective: str


# ==================================================
# Situation Reflection
# ==================================================

class AIReflectionRequest(AIModel):

    situation: str
    location: str | None = None
    people: list[str] = Field(default_factory=list)
    spoken_words: str | None = None
    additional_context: str | None = None

    emotions: list[str] = Field(default_factory=list)
    body_sensations: list[str] = Field(default_factory=list)

    previous_readings: list[str] | None = None
    rejected_readings: list[str] | None = None
    user_feedback: str | None = None


class AIReflectionResponse(AIResponseBase):

    summary: str
    readings: list[AIReading]


# ==================================================
# Message Analysis
# ==================================================

class AIMessageRequest(AIModel):

    message: str
    sender: str | None = None
    relationship: str | None = None
    context: str | None = None

    emotions: list[str] = Field(default_factory=list)
    unclear_parts: list[str] = Field(default_factory=list)


class AIMessageReading(AIModel):

    text: str
    supporting_evidence: list[str]
    perspective: str


class AIMessageResponse(AIResponseBase):

    literal_meaning: str
    possible_tones: list[str]
    readings: list[AIMessageReading]


# ==================================================
# Emotion Exploration
# ==================================================

class AIEmotionRequest(AIModel):

    free_text: str
    emotions: list[str] = Field(default_factory=list)
    physical_sensations: list[str] = Field(default_factory=list)


class AIPossibleEmotion(AIModel):

    emotion: str
    supporting_factors: list[str]


class AIEmotionResponse(AIResponseBase):

    summary: str
    reported_emotions: list[str]
    possible_emotions: list[AIPossibleEmotion]

    reported_physical_sensations: list[str]
    related_factors: list[str]
    possible_needs: list[str]

    readings: list[AIReading]


# ==================================================
# Suggested Response Generation
# ==================================================

class AISuggestedResponseRequest(AIModel):

    original_message: str | None = None
    original_situation: str | None = None
    recipient: str | None = None

    user_intention: str
    communication_goal: str | None = None
    personal_boundaries: list[str] = Field(default_factory=list)

    preferred_tone: str | None = None
    preferred_length: str | None = None


class AISuggestedResponse(AIResponseBase):

    understood_intention: str
    response_type: Literal[
        "reply",
        "clarifying_question",
        "none"
    ]
    tone: str
    suggested_response: str
