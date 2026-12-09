from datetime import UTC, datetime
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy import delete, select
from sqlalchemy.exc import IntegrityError

from app.models import RevokedToken, User, utcnow
from app.schemas import TokenOut, UserCreate, UserOut
from app.security import (
    DB,
    DUMMY_HASH,
    CurrentUser,
    TokenPayload,
    create_access_token,
    password_hash,
    unauthorized,
)

router = APIRouter(prefix="/users", tags=["users"])


@router.post("/register", response_model=UserOut, status_code=status.HTTP_201_CREATED)
def register(body: UserCreate, db: DB):
    user = User(
        name=body.name, email=body.email, password=password_hash.hash(body.password)
    )
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        raise HTTPException(status.HTTP_409_CONFLICT, "E-mail já cadastrado")
    return user


@router.post("/login", response_model=TokenOut)
def login(form: Annotated[OAuth2PasswordRequestForm, Depends()], db: DB):
    """Form OAuth2: envie o e-mail no campo `username`."""
    user = db.scalar(select(User).where(User.email == form.username.lower()))
    valid = password_hash.verify(form.password, user.password if user else DUMMY_HASH)
    if user is None or not valid:
        raise unauthorized("E-mail ou senha inválidos")
    return TokenOut(access_token=create_access_token(user.id))


@router.post("/logout", status_code=status.HTTP_204_NO_CONTENT)
def logout(payload: TokenPayload, db: DB) -> None:
    db.execute(delete(RevokedToken).where(RevokedToken.expires_at < utcnow()))
    expires_at = datetime.fromtimestamp(payload["exp"], UTC).replace(tzinfo=None)
    db.merge(RevokedToken(jti=payload["jti"], expires_at=expires_at))
    db.commit()


@router.get("/me", response_model=UserOut)
def me(user: CurrentUser):
    return user
