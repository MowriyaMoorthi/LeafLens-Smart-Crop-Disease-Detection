import pytest
from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app, raise_server_exceptions=False)


def test_root_endpoint():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json() == {"message": "Smart Crop Farming Assistant API is running"}


def test_cors_headers():
    response = client.options(
        "/",
        headers={
            "Origin": "http://localhost:3000",
            "Access-Control-Request-Method": "GET",
        },
    )
    assert response.status_code == 200
    assert response.headers.get("access-control-allow-origin") in ["*", "http://localhost:3000"]


def test_upload_non_image_file():
    response = client.post(
        "/api/v1/detection/upload",
        files={"file": ("test.txt", b"not an image", "text/plain")},
    )
    assert response.status_code == 400
    assert "Only JPG, JPEG, PNG and WEBP" in response.json()["detail"]


def test_predict_non_image_file():
    response = client.post(
        "/api/v1/detection/predict",
        files={"file": ("test.txt", b"not an image", "text/plain")},
    )
    assert response.status_code == 400
    assert "Only JPG, JPEG, PNG and WEBP" in response.json()["detail"]


def test_unhandled_exception_handler():
    # Route that triggers an intentional exception to test global exception handler
    @app.get("/test-500-error")
    async def trigger_error():
        raise RuntimeError("Test unexpected error")

def test_auth_me_unauthorized():
    # FastAPI HTTPBearer returns 403 Forbidden when no Authorization header is present
    response = client.get("/api/v1/auth/me")
    assert response.status_code == 403


def test_auth_me_with_valid_token(monkeypatch):
    from app.security.jwt import create_access_token
    from bson import ObjectId

    test_user_id = str(ObjectId())

    async def fake_find_by_id(user_id):
        if user_id == test_user_id:
            return {
                "_id": ObjectId(test_user_id),
                "name": "Test Farmer",
                "email": "farmer@example.com",
                "phone_number": "+919876543210",
            }
        return None

    monkeypatch.setattr("app.api.v1.endpoints.auth.find_user_by_id", fake_find_by_id)

    token = create_access_token(test_user_id)
    response = client.get(
        "/api/v1/auth/me",
        headers={"Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200
    data = response.json()
    assert data["id"] == test_user_id
    assert data["name"] == "Test Farmer"
    assert data["email"] == "farmer@example.com"

