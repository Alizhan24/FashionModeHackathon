"""
Application settings loaded from environment variables.

Uses pydantic-settings for typed, validated configuration
with automatic .env file reading.
"""

from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Immutable application configuration.

    All values are loaded from environment variables or a `.env` file
    located in the project root (one level above `app/`).
    """

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
    )

    supabase_url: str
    supabase_anon_key: str
    supabase_service_role_key: str
    supabase_jwt_secret: str

    app_title: str = "AVISHU Superapp MVP"
    app_version: str = "1.0.0"
    debug: bool = False

    cors_origins: list[str] = ["*"]


@lru_cache
def get_settings() -> Settings:
    """Singleton accessor — parsed once, cached forever."""
    return Settings()  # type: ignore[call-arg]
