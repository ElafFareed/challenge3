from fastapi import FastAPI, HTTPException, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from groq import APIError
from pydantic import BaseModel, ValidationError

from Backend.services.groq_service import GroqService

from Backend.services.request_validator import (
    enforce_request_rules,
    AIRequestValidationError
)

from Backend.services.response_validator import (
    enforce_application_rules,
    enforce_regeneration_rules
)

from Backend.prompts.prompt_loader import (
    load_prompt,
    PROMPT_VERSION
)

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


app = FastAPI(
    title="Revisit AI Backend",
    version="0.2.0"
)


# ==================================================
# Health Check
# ==================================================

@app.exception_handler(RequestValidationError)
async def request_validation_error(
    request: Request,
    exc: RequestValidationError
):

    return JSONResponse(
        status_code=422,
        content={
            "detail": "Invalid request data."
        }
    )


@app.get("/health")
async def health():

    return {
        "status": "ok",
        "service": "Revisit AI Backend",
        "prompt_version": PROMPT_VERSION
    }


# ==================================================
# Shared AI Processing
# ==================================================

async def process_ai_request(
    request: BaseModel,
    task: str,
    response_model: type[BaseModel]
):

    try:

        user_input = request.model_dump(
            exclude_none=True
        )

        try:

            enforce_request_rules(task, user_input)

        except AIRequestValidationError:

            raise HTTPException(
                status_code=422,
                detail="Invalid or excessive AI input."
            )

        system_prompt, user_prompt = load_prompt(
            task,
            user_input
        )

        service = GroqService()

        result = await service.generate_json(

            system_prompt=system_prompt,
            user_input=user_input,
            user_prompt=user_prompt,

            schema_name=response_model.__name__,
            schema=response_model.model_json_schema()
        )

        validated_response = response_model.model_validate(
            result
        )

        enforce_application_rules(
            validated_response.model_dump(),
            task
        )

        if task == "situation":

            enforce_regeneration_rules(
                validated_response.model_dump(),
                user_input.get("rejected_readings")
            )

        return validated_response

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
        "situation",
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
        "message",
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
        "emotion",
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
        "response",
        AISuggestedResponse
    )
