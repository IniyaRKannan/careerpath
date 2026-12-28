from functools import lru_cache
from pathlib import Path

from pydantic_settings import BaseSettings, SettingsConfigDict

BACKEND_DIR = Path(__file__).resolve().parents[2]
REPO_ROOT = BACKEND_DIR.parent


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=str(BACKEND_DIR / ".env"),
        env_file_encoding="utf-8",
        extra="ignore",
    )

    DATABASE_URL: str = (
        "postgresql+psycopg2://careerpath:careerpath_password@localhost:5432/careerpath"
    )
    JWT_SECRET: str = "dev-insecure-secret-change-in-env"
    JWT_ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60

    GEMINI_API_KEY: str = ""
    GEMINI_MODEL: str = "gemini-2.5-flash"

    CHROMA_PERSIST_DIR: str = "./chroma_data"
    EMBEDDING_MODEL: str = "all-MiniLM-L6-v2"

    MAX_UPLOAD_SIZE_BYTES: int = 10 * 1024 * 1024  # 10 MB

    @property
    def chroma_persist_path(self) -> Path:
        raw = Path(self.CHROMA_PERSIST_DIR)
        if raw.is_absolute():
            return raw
        return (BACKEND_DIR / raw).resolve()

    @property
    def upload_dir(self) -> Path:
        return (BACKEND_DIR / "uploads").resolve()

    @property
    def industry_docs_dir(self) -> Path:
        return (REPO_ROOT / "data" / "industry_docs").resolve()

    @property
    def sqlalchemy_database_url(self) -> str:
        # Normalize legacy postgres:// URLs for SQLAlchemy 2.x + psycopg2
        if self.DATABASE_URL.startswith("postgres://"):
            return self.DATABASE_URL.replace(
                "postgres://", "postgresql+psycopg2://", 1
            )
        if (
            self.DATABASE_URL.startswith("postgresql://")
            and "+psycopg" not in self.DATABASE_URL
        ):
            return self.DATABASE_URL.replace(
                "postgresql://", "postgresql+psycopg2://", 1
            )
        return self.DATABASE_URL


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
