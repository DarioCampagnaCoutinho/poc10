"""Testes de ponta a ponta contra a API no ar (docker compose up)."""

import os
from uuid import uuid4

import httpx
import pytest

BASE_URL = os.getenv("API_URL", "http://localhost:8010")
PASSWORD = "senha-segura"


@pytest.fixture
def client():
    with httpx.Client(base_url=BASE_URL) as c:
        yield c


def test_health(client):
    assert client.get("/health").json() == {"status": "ok"}


def new_user(client):
    email = f"{uuid4().hex}@example.com"
    r = client.post(
        "/users/register", json={"name": "Ana", "email": email, "password": PASSWORD}
    )
    assert r.status_code == 201
    assert "password" not in r.json()
    r = client.post("/users/login", data={"username": email, "password": PASSWORD})
    assert r.status_code == 200
    return email, {"Authorization": f"Bearer {r.json()['access_token']}"}


def test_auth_flow(client):
    email, auth = new_user(client)
    assert client.get("/users/me", headers=auth).json()["email"] == email

    body = {"name": "Outra", "email": email.upper(), "password": PASSWORD}
    assert client.post("/users/register", json=body).status_code == 409
    for username in (email, "ninguem@example.com"):
        r = client.post("/users/login", data={"username": username, "password": "x"})
        assert r.status_code == 401

    assert client.post("/users/logout", headers=auth).status_code == 204
    assert client.get("/users/me", headers=auth).status_code == 401


def test_requires_valid_token(client):
    assert client.get("/tasks").status_code == 401
    bad = {"Authorization": "Bearer invalido"}
    assert client.get("/tasks", headers=bad).status_code == 401


def test_task_crud(client):
    _, auth = new_user(client)
    r = client.post(
        "/tasks", json={"title": "Estudar", "description": "FastAPI 🚀"}, headers=auth
    )
    assert r.status_code == 201
    task = r.json()
    assert task["data"] == task["data_update"]
    url = f"/tasks/{task['id']}"

    assert client.get(url, headers=auth).json() == task
    assert client.get("/tasks", headers=auth).json() == [task]

    updated = client.patch(url, json={"title": "Revisar"}, headers=auth).json()
    assert updated["title"] == "Revisar"
    assert updated["description"] == "FastAPI 🚀"
    assert updated["data"] == task["data"]
    assert updated["data_update"] >= task["data_update"]
    assert client.patch(url, json={"title": None}, headers=auth).status_code == 422

    assert client.delete(url, headers=auth).status_code == 204
    assert client.get(url, headers=auth).status_code == 404


def test_tasks_are_private(client):
    _, owner = new_user(client)
    _, other = new_user(client)
    task = client.post("/tasks", json={"title": "Privada"}, headers=owner).json()
    url = f"/tasks/{task['id']}"

    assert client.get("/tasks", headers=other).json() == []
    assert client.get(url, headers=other).status_code == 404
    assert client.patch(url, json={"title": "x"}, headers=other).status_code == 404
    assert client.delete(url, headers=other).status_code == 404
    assert client.get(url, headers=owner).status_code == 200
