from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_home():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["status"] == "running"


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_metrics():
    response = client.get("/metrics")
    assert response.status_code == 200
    assert "http_requests_total" in response.text


def test_failure_injection_disabled(monkeypatch):
    monkeypatch.delenv("ENABLE_FAILURE_INJECTION", raising=False)
    response = client.post("/simulate-crash")
    assert response.status_code == 403
