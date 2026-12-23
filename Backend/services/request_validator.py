import json


class AIRequestValidationError(ValueError):
    """Raised when input violates Revisit request rules."""


MAX_INPUT_CHARACTERS = 16000

REQUIRED_FIELDS = {
    "situation": "situation",
    "message": "message",
    "emotion": "free_text",
    "response": "user_intention"
}


def enforce_request_rules(
    task: str,
    user_input: dict
) -> None:

    if task not in REQUIRED_FIELDS:

        raise AIRequestValidationError(
            "Unsupported AI task"
        )

    required_field = REQUIRED_FIELDS[task]

    value = user_input.get(required_field, "")

    if not isinstance(value, str) or not value.strip():

        raise AIRequestValidationError(
            "Required input cannot be empty"
        )

    serialized_input = json.dumps(
        user_input,
        ensure_ascii=False
    )

    if len(serialized_input) > MAX_INPUT_CHARACTERS:

        raise AIRequestValidationError(
            "Input exceeds the permitted length"
        )
