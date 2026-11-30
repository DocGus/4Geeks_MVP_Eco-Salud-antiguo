import pytest
from app.core.config import CLAVE_SECRETA_EJEMPLO, Settings
from pydantic import ValidationError

URL_VALIDA = "postgresql+asyncpg://usuario:contrasena@localhost:5432/sanarte_dev"
CLAVE_VALIDA = "una-clave-propia-para-pruebas"


def crear_settings(**cambios) -> Settings:
    valores = {"DATABASE_URL": URL_VALIDA, "SECRET_KEY": CLAVE_VALIDA, **cambios}
    return Settings(_env_file=None, **valores)


def test_configuracion_valida_usa_120_minutos_por_defecto():
    configuracion = crear_settings()
    assert configuracion.ACCESS_TOKEN_EXPIRE_MINUTES == 120
    assert configuracion.ALGORITHM == "HS256"


@pytest.mark.parametrize(
    "url",
    [
        "postgresql://usuario:contrasena@localhost:5432/sanarte_dev",
        "mysql+aiomysql://usuario:contrasena@localhost/sanarte_dev",
        "no-es-una-url",
    ],
)
def test_rechaza_url_que_no_usa_postgresql_asyncpg(url):
    with pytest.raises(ValidationError):
        crear_settings(DATABASE_URL=url)


@pytest.mark.parametrize("clave", ["", "   ", CLAVE_SECRETA_EJEMPLO])
def test_rechaza_clave_secreta_vacia_o_de_ejemplo(clave):
    with pytest.raises(ValidationError):
        crear_settings(SECRET_KEY=clave)


@pytest.mark.parametrize("minutos", [0, -5])
def test_rechaza_vigencia_de_token_no_positiva(minutos):
    with pytest.raises(ValidationError):
        crear_settings(ACCESS_TOKEN_EXPIRE_MINUTES=minutos)


def test_errores_de_validacion_no_exponen_la_contrasena_de_la_url():
    with pytest.raises(ValidationError) as error:
        crear_settings(
            DATABASE_URL="postgresql://usuario:secreto-visible@localhost/sanarte_dev"
        )
    assert "secreto-visible" not in str(error.value)
