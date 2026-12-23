import json

from groq import AsyncGroq

from Backend.config import get_settings


class GroqService:

    def __init__(self):
        self.settings = get_settings()

    async def generate_json(
        self,
        system_prompt: str,
        user_input: dict,
        schema_name: str,
        schema: dict,
        user_prompt: str | None = None
    ) -> dict:

        if user_prompt is None:

            user_prompt = json.dumps(
                user_input,
                ensure_ascii=False
            )

        async with AsyncGroq(
            api_key=self.settings.groq_api_key,
            timeout=30.0,
            max_retries=1
        ) as client:

            completion = await client.chat.completions.create(

                model=self.settings.groq_model,

                messages=[
                    {
                        "role": "system",
                        "content": system_prompt
                    },
                    {
                        "role": "user",
                        "content": user_prompt
                    }
                ],

                # Tested generation settings

                max_completion_tokens=8192,
                reasoning_effort="medium",
                reasoning_format="hidden",

                # Strict structured output

                response_format={
                    "type": "json_schema",
                    "json_schema": {
                        "name": schema_name,
                        "strict": True,
                        "schema": schema
                    }
                }
            )

        choice = completion.choices[0]

        if choice.finish_reason != "stop":
            raise RuntimeError(
                "AI response did not finish normally."
            )

        content = choice.message.content

        if not content:
            raise RuntimeError(
                "AI returned an empty response."
            )

        result = json.loads(content)

        if not isinstance(result, dict):
            raise ValueError(
                "AI response must be a JSON object."
            )

        return result
