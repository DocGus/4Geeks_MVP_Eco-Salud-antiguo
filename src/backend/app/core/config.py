from pathlib import Path

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict
from sqlalchemy.engine import make_url

# config.py está en <raíz>/src/backend/app/core/, por lo que el .env de la raíz
# se localiza sin depender del directorio desde el que se ejecute la aplicación.
RAIZ_PROYECTO = Path(__file__).resolve().parents[4]
CLAVE_SECRETA_EJEMPLO = "replace_with_a_secure_secret_key"
DRIVER_BASE_DATOS = "postgresql+asyncpg"


class Settings(BaseSettings):
    DATABASE_URL: str
    SECRET_KEY: str
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 120

    model_config = SettingsConfigDict(
        env_file=RAIZ_PROYECTO / ".env",
        env_file_encoding="utf-8",
        extra="ignore",
        # Evita que un error de validación muestre la contraseña de la URL o la clave secreta.
        hide_input_in_errors=True,
    )

    @field_validator("DATABASE_URL")
    @classmethod
    def validar_url_base_datos(cls, valor: str) -> str:
        try:
            url = make_url(valor)
        except Exception as error:
            raise ValueError("DATABASE_URL no es una URL válida") from error
        if url.drivername != DRIVER_BASE_DATOS:
            raise ValueError(
                f"DATABASE_URL debe usar el esquema {DRIVER_BASE_DATOS}://"
            )
        return valor

    @field_validator("SECRET_KEY")
    @classmethod
    def validar_clave_secreta(cls, valor: str) -> str:
        if not valor.strip() or valor == CLAVE_SECRETA_EJEMPLO:
            raise ValueError(
                "SECRET_KEY debe ser una clave propia, no vacía ni el valor de ejemplo"
            )
        return valor

    @field_validator("ACCESS_TOKEN_EXPIRE_MINUTES")
    @classmethod
    def validar_vigencia_token(cls, valor: int) -> int:
        if valor <= 0:
            raise ValueError("ACCESS_TOKEN_EXPIRE_MINUTES debe ser mayor que cero")
        return valor


settings = Settings()
