"""
app/config/settings.py
------------------------
Loads configuration from environment variables (via a local .env file)
into ONE typed object called `settings`.

Beginner note:
Instead of writing `os.getenv("APP_NAME")` scattered across the code,
we load every setting ONCE here. Every other file just does:

    from app.config.settings import settings
    settings.APP_NAME

Pydantic also validates types automatically and raises a clear error
at startup if something required is missing or the wrong type.

IMPORTANT (security rule from the project spec): never hardcode
secrets in source code. Real values belong in a local `.env` file
(which should never be committed to version control) — `.env.example`
in the project root just documents WHICH variables exist.
"""

from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict

BASE_DIR = Path(__file__).resolve().parents[2]


class Settings(BaseSettings):
    # ---- App ----
    APP_NAME: str = "Smart Crop Farming Assistant API"
    APP_ENV: str = "development"
    DEBUG: bool = True

    # ---- CORS ----
    CORS_ALLOWED_ORIGINS: str = "*"
    # ---- Database (Module 6) ----
    MONGO_URI: str = "mongodb://localhost:27017"
    MONGO_DB_NAME: str = "smart_crop_farming_db"

    # ---- JWT Authentication (Module 7) ----
    JWT_SECRET_KEY: str = "CHANGE_THIS_IN_ENV"
    JWT_ALGORITHM: str = "HS256"
    JWT_ACCESS_TOKEN_EXPIRE_MINUTES: int = 30

    # ---- OTP Authentication ----
    OTP_EXPIRE_MINUTES: int = 5
    TWILIO_ENABLED: bool = False
    TWILIO_ACCOUNT_SID: str = ""
    TWILIO_AUTH_TOKEN: str = ""
    TWILIO_PHONE_NUMBER: str = ""

    # ---- Firebase Authentication ----
    FIREBASE_CREDENTIALS_PATH: str = str(
        BASE_DIR / "firebase-service-account.json"
    )
    GOOGLE_CLIENT_ID: str = (
        "463654374961-bb26rpr8fq7mb0o5ahdfkaf755c91mgl.apps.googleusercontent.com"
    )

    # ---- Supabase Authentication ----
    SUPABASE_URL: str = ""
    SUPABASE_ANON_KEY: str = ""
    SUPABASE_SERVICE_ROLE_KEY: str = ""
    SUPABASE_JWT_SECRET: str = ""
    SUPABASE_JWT_ALGORITHM: str = "HS256"

    @property
    def cors_origins_list(self) -> list[str]:
        """Turns 'a,b,c' from .env into ['a', 'b', 'c'] for FastAPI's CORS middleware."""
        if self.CORS_ALLOWED_ORIGINS.strip() == "*":
            return ["*"]
        return [origin.strip() for origin in self.CORS_ALLOWED_ORIGINS.split(",")]

    model_config = SettingsConfigDict(
        env_file=BASE_DIR / ".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )


settings = Settings()