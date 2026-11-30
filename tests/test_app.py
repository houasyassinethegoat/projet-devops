import os
from app.main import app


def test_health():
    client = app.test_client()
    r = client.get("/health")
    assert r.status_code == 200
    assert r.data == b"OK"


def test_home():
    client = app.test_client()
    r = client.get("/")
    assert r.status_code == 200
    assert b"Hello DevOps" in r.data


def test_version():
    client = app.test_client()
    r = client.get("/version")
    assert r.status_code == 200
    assert r.get_json()["version"] == os.environ.get("APP_VERSION", "1.0.2")