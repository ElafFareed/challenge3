from fastapi import FastAPI, HTTPException
from groq import APIError
from pydantic import BaseModel, ValidationError

from Backend.services.groq_service import GroqService

from Backend.schemas.ai_models import (
    AIReflectionRequest,
    AIReflectionResponse,
    AIMessageRequest,
    AIMessageResponse,
    AIEmotionRequest,
    AIEmotionResponse,
    AISuggestedResponseRequest,
    AISuggestedResponse,
)

from Backend.prompts.integration_prompts import (
    SITUATION_PROMPT,
    MESSAGE_PROMPT,
    EMOTION_PROMPT,
    RESPONSE_PROMPT,
)


app = FastAPI(
    title="Revisit AI Backend",
    version="0.1.0"
)


# ==================================================
# Health Check
# ==================================================

@app.get("/health")
async def health():

    return {
        "status": "ok",
        "service": "Revisit AI Backend"
    }


# ==================================================
# Shared AI Processing
# ==================================================

async def process_ai_request(
    request: BaseModel,
    prompt: str,
    response_model: type[BaseModel]
):

    try:

        service = GroqService()

        result = await service.generate_json(
            system_prompt=prompt,
            user_input=request.model_dump(exclude_none=True),
            schema_name=response_model.__name__,
            schema=response_model.model_json_schema()
        )

        return response_model.model_validate(result)

    except APIError:

        raise HTTPException(
            status_code=502,
            detail="AI provider request failed."
        )

    except (ValidationError, ValueError, RuntimeError):

        raise HTTPException(
            status_code=502,
            detail="AI response could not be processed."
        )


# ==================================================
# Situation Reflection
# ==================================================

@app.post(
    "/reflection",
    response_model=AIReflectionResponse
)
async def generate_reflection(request: AIReflectionRequest):

    return await process_ai_request(
        request,
        SITUATION_PROMPT,
        AIReflectionResponse
    )


# ==================================================
# Message Analysis
# ==================================================

@app.post(
    "/message",
    response_model=AIMessageResponse
)
async def analyze_message(request: AIMessageRequest):

    return await process_ai_request(
        request,
        MESSAGE_PROMPT,
        AIMessageResponse
    )


# ==================================================
# Emotion Exploration
# ==================================================

@app.post(
    "/emotion",
    response_model=AIEmotionResponse
)
async def analyze_emotions(request: AIEmotionRequest):

    return await process_ai_request(
        request,
        EMOTION_PROMPT,
        AIEmotionResponse
    )


# ==================================================
# Suggested Response
# ==================================================

@app.post(
    "/response",
    response_model=AISuggestedResponse
)
async def generate_response(
    request: AISuggestedResponseRequest
):

    return await process_ai_request(
        request,
        RESPONSE_PROMPT,
        AISuggestedResponse
    )
