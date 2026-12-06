import asyncio
from datetime import date, timedelta

from httpx import ASGITransport, AsyncClient

from app.api.v1.endpoints.crop_growth import get_crop_growth_service
from app.main import app
from app.security.dependencies import get_current_user
from app.services.crop_growth_service import CropGrowthService


async def _verify_crop_growth_endpoint():
    original_overrides = app.dependency_overrides.copy()
    today = date.today()

    class FakeFarmRepository:
        async def find_for_user(self, user_id: str, farm_id: str):
            if user_id != "user-1" or farm_id != "farm-1":
                return None
            return {
                "_id": farm_id,
                "farm_name": "North Field",
                "name": "North Field",
                "crop_name": "Rice",
                "crop_variety": "Basmati",
                "planting_date": (today - timedelta(days=45)).isoformat(),
                "expected_harvest_date": (today + timedelta(days=55)).isoformat(),
            }

    app.dependency_overrides[get_current_user] = lambda: "user-1"
    app.dependency_overrides[get_crop_growth_service] = lambda: CropGrowthService(
        FakeFarmRepository()
    )
    try:
        async with AsyncClient(
            transport=ASGITransport(app=app),
            base_url="http://test",
        ) as client:
            response = await client.get("/api/v1/crop-growth/farm-1")
            assert response.status_code == 200, response.text
            payload = response.json()
            assert payload["current_growth_stage"] == "Vegetative"
            assert payload["growth_progress_percent"] == 45.0
            missing_farm_response = await client.get(
                "/api/v1/crop-growth/other-farm"
            )
            assert missing_farm_response.status_code == 404
    finally:
        app.dependency_overrides.clear()
        app.dependency_overrides.update(original_overrides)


def test_crop_growth_endpoint_returns_authenticated_farm_growth():
    asyncio.run(_verify_crop_growth_endpoint())
