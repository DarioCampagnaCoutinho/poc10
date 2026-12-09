from datetime import UTC, datetime
from typing import Annotated

from pydantic import AfterValidator, BaseModel, ConfigDict, EmailStr, Field

Email = Annotated[EmailStr, Field(max_length=255), AfterValidator(str.lower)]
UTCDatetime = Annotated[datetime, AfterValidator(lambda d: d.replace(tzinfo=UTC))]
Title = Annotated[str, Field(min_length=1, max_length=200)]
# TEXT no MySQL comporta 65.535 bytes; utf8mb4 usa até 4 bytes por caractere.
Description = Annotated[str, Field(max_length=16000)]


class UserCreate(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    email: Email
    password: str = Field(min_length=8, max_length=128)


class UserOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    email: str


class TokenOut(BaseModel):
    access_token: str
    token_type: str = "bearer"


class TaskCreate(BaseModel):
    title: Title
    description: Description | None = None


class TaskUpdate(BaseModel):
    # Campos omitidos não são alterados; title não aceita null explícito.
    title: Title = Field(default=None)
    description: Description | None = None


class TaskOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    description: str | None
    data: UTCDatetime
    data_update: UTCDatetime
