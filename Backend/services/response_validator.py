class AIResponseValidationError(ValueError):
    """Raised when an AI response violates Revisit application rules."""


ALLOWED_STATUSES = {
    "ok",
    "insufficient_information",
    "safety_support"
}

ALLOWED_TASKS = {
    "situation",
    "message",
    "emotion",
    "response"
}


def validate_application_rules(
    parsed: dict,
    task: str
) -> list[str]:

    errors = []

    # MARK: - General Validation

    if not isinstance(parsed, dict):

        return ["Response must be a JSON object"]

    if task not in ALLOWED_TASKS:

        return ["Unsupported AI task"]

    status = parsed.get("status")

    if status not in ALLOWED_STATUSES:

        errors.append("Invalid response status")

    # MARK: - Required User Notice

    if status in {
        "insufficient_information",
        "safety_support"
    }:

        if not parsed.get("user_notice", "").strip():

            errors.append(
                "user_notice is required for this status"
            )

    # MARK: - Safety Response

    if status == "safety_support":

        if parsed.get("readings"):

            errors.append(
                "Safety response contains ordinary readings"
            )

        if parsed.get("suggested_response", "").strip():

            errors.append(
                "Safety response contains an ordinary reply"
            )

    # MARK: - Response Generation

    if task == "response":

        if status == "ok":

            if not parsed.get(
                "suggested_response", ""
            ).strip():

                errors.append(
                    "Suggested response is empty"
                )

            if parsed.get("response_type") == "none":

                errors.append(
                    "Normal response has response_type=none"
                )

        elif status in {
            "insufficient_information",
            "safety_support"
        }:

            if parsed.get("response_type") != "none":

                errors.append(
                    "Non-normal response must use response_type=none"
                )

            if parsed.get("suggested_response", "").strip():

                errors.append(
                    "Non-normal response contains a suggested reply"
                )

    return errors


def enforce_application_rules(
    parsed: dict,
    task: str
) -> None:

    errors = validate_application_rules(
        parsed,
        task
    )

    if errors:

        raise AIResponseValidationError(
            "; ".join(errors)
        )


# Regeneration validation

def normalize_reading(text: str) -> str:

    import unicodedata

    normalized = unicodedata.normalize(
        "NFKC",
        text
    ).casefold()

    return "".join(
        char
        for char in normalized
        if not char.isspace()
        and not unicodedata.category(char).startswith("P")
    )


def enforce_regeneration_rules(
    parsed: dict,
    rejected_readings: list[str] | None
) -> None:

    if parsed.get("status") != "ok":
        return

    if not rejected_readings:
        return

    rejected = {
        normalize_reading(reading)
        for reading in rejected_readings
        if reading.strip()
    }

    for reading in parsed.get("readings", []):

        text = normalize_reading(
            reading.get("text", "")
        )

        if text and text in rejected:

            raise AIResponseValidationError(
                "AI repeated a rejected interpretation"
            )
