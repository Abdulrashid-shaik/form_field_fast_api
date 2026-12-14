from pathlib import Path
from pydantic_settings import BaseSettings, SettingsConfigDict

BASE_DIR = Path(__file__).resolve().parents[2]
# print(list(Path(__file__).resolve().parents))
# print("asdfghjkl",(Path(__file__).resolve()))
# print("asdfghjkl",(Path(__file__)))
class Settings(BaseSettings):
    APP_NAME : str = "FORM & FIELD API"
    DEBUG : bool = True
    SECRET_KEY : str
    DB_HOST:str = "localhost"
    DB_PORT:int = 3306
    DB_USER:str
    DB_PASSWORD : str
    DB_NAME : str = "form_field_db"
    CORS_ORIGIN : list[str] = ["http://localhost:5173"]
    model_config = SettingsConfigDict(
        env_file=BASE_DIR / ".env",
        env_file_encoding="utf-8",
        extra="ignore",
        )
settings = Settings()
print(settings.APP_NAME)
print(settings.DEBUG)
print(settings.CORS_ORIGIN)

