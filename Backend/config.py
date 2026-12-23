import os
from pathlib import Path
from dataclasses import dataclass, field

from dotenv import load_dotenv


# Load environment variables from Backend/.env
BASE_DIR = Path(__file__).resolve().parent
load_dotenv(BASE_DIR / ".env")


@dataclass(frozen=True)
class Settings:

    groq_api_key: str = field(repr=False)
    groq_model: str


def get_settings() -> Settings:

    api_key = os.getenv("GROQ_API_KEY", "").strip()

    model = os.getenv(
        "GROQ_MODEL",
        "openai/gpt-oss-120b"
    ).strip()

    if not api_key:
        raise RuntimeError("GROQ_API_KEY is missing.")

    if not model:
        raise RuntimeError("GROQ_MODEL is missing.")

    return Settings(
        groq_api_key=api_key,
        groq_model=model
    )
