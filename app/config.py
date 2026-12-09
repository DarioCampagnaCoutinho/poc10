from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict
from sqlalchemy import URL


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    mysql_host: str = "localhost"
    mysql_port: int = 3306
    mysql_database: str = "tasks"
    mysql_user: str = "tasks"
    mysql_password: str
    # Caminho do certificado da CA; quando definido, a conexão usa TLS.
    mysql_ssl_ca: str | None = None
    mysql_ssl_verify_identity: bool = True

    jwt_secret: str = Field(min_length=32)
    jwt_algorithm: str = "HS256"
    jwt_expire_minutes: int = 60

    @property
    def database_url(self) -> URL:
        return URL.create(
            "mysql+pymysql",
            username=self.mysql_user,
            password=self.mysql_password,
            host=self.mysql_host,
            port=self.mysql_port,
            database=self.mysql_database,
            query={"charset": "utf8mb4"},
        )

    @property
    def database_connect_args(self) -> dict:
        if not self.mysql_ssl_ca:
            return {}
        return {
            "ssl_ca": self.mysql_ssl_ca,
            "ssl_verify_cert": True,
            "ssl_verify_identity": self.mysql_ssl_verify_identity,
        }


settings = Settings()
