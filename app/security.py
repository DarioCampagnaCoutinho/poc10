from datetime import UTC, datetime, timedelta
from typing import Annotated, Any
from uuid import uuid4

import jwt
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from pwdlib import PasswordHash
from sqlalchemy.orm import Session

from app.config import settings
from app.database import get_db
from app.models import RevokedToken, User

password_hash = PasswordHash.recommended()
# Verificado quando o e-mail não existe, para o tempo de resposta não revelar isso.
DUMMY_HASH = password_hash.hash("dummy-password")

oauth2_scheme = OAuth2PasswordBearer(tokenUrl="users/login")

DB = Annotated[Session, Depends(get_db)]


def create_access_token(user_id: int) -> str:
    now = datetime.now(UTC)
    payload = {
        "sub": str(user_id),
        "jti": uuid4().hex,
        "iat": now,
        "exp": now + timedelta(minutes=settings.jwt_expire_minutes),
    }
    return jwt.encode(payload, settings.jwt_secret, algorithm=settings.jwt_algorithm)


def unauthorized(detail: str) -> HTTPException:
    return HTTPException(
        status.HTTP_401_UNAUTHORIZED, detail, headers={"WWW-Authenticate": "Bearer"}
    )


def get_token_payload(
    token: Annotated[str, Depends(oauth2_scheme)], db: DB
) -> dict[str, Any]:
    try:
        payload = jwt.decode(
            token,
            settings.jwt_secret,
            algorithms=[settings.jwt_algorithm],
            options={"require": ["sub", "jti", "exp"]},
        )
    except jwt.InvalidTokenError:
        raise unauthorized("Token inválido ou expirado")
    if db.get(RevokedToken, payload["jti"]):
        raise unauthorized("Token inválido ou expirado")
    return payload


TokenPayload = Annotated[dict[str, Any], Depends(get_token_payload)]


def get_current_user(payload: TokenPayload, db: DB) -> User:
    user = db.get(User, int(payload["sub"]))
    if user is None:
        raise unauthorized("Token inválido ou expirado")
    return user


CurrentUser = Annotated[User, Depends(get_current_user)]
