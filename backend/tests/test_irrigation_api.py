import asyncio

from bson import ObjectId
from httpx import ASGITransport, AsyncClient

from app.config.database import close_mongo_connection, connect_to_mongo, mongodb
from app.main import app
from app.security.dependencies import get_current_user
from app.services import irrigation_service


async def _verify_irrigation_recommendation():
    await connect_to_mongo()
    user_id = str(ObjectId())
    original_overrides = app.dependency_overrides.copy()
    transport = ASGITransport(app=app)
    farm_id = None

    try:
        async with AsyncClient(transport=transport, base_url="http://test") as client:
            app.dependency_overrides[get_current_user] = lambda: user_id

            create_response = await client.post(
                "/api/v1/farms/",
                json={
                    "name": "Greenfield Farm",
                    "location": "Chennai",
                    "crop_name": "Rice",
                    "crop_variety": "Basmati 370",
                    "area": 2.5,
                    "planting_date": "2026-05-01",
                    "expected_harvest_date": "2026-09-30",
                    "notes": "Irrigation scheduled weekly.",
                },
            )
            assert create_response.status_code == 201, create_response.text
            farm_id = create_response.json()["id"]

            async def fake_get_recommendation(self, user_id_value, farm_value):
                return {
                    "farm_id": farm_value,
                    "farm_name": "Greenfield Farm",
                    "crop_name": "Rice",
                    "status": "Irrigation Recommended",
                    "recommended_action": "Schedule irrigation soon.",
                    "reason": "Warm and dry conditions increase crop water demand.",
                    "next_recommended_time": "Tomorrow, 06:00 AM",
                    "current_weather": "Mostly clear",
                    "temperature": 32.4,
                    "humidity": 48,
                    "rain_forecast_mm": 1.2,
                    "source_note": "Weather/crop-based recommendation — soil sensor data unavailable.",
                }

            irrigation_service.IrrigationService.get_recommendation = fake_get_recommendation

            response = await client.get(f"/api/v1/irrigation/recommendation?farm_id={farm_id}")
            assert response.status_code == 200, response.text
            payload = response.json()
            assert payload["farm_name"] == "Greenfield Farm"
            assert payload["status"] == "Irrigation Recommended"
            assert "soil sensor data unavailable" in payload["source_note"]
    finally:
        if farm_id is not None:
            await mongodb.db.farms.delete_one({"_id": ObjectId(farm_id)})
        app.dependency_overrides.clear()
        app.dependency_overrides.update(original_overrides)
        await close_mongo_connection()


def test_irrigation_recommendation_endpoint():
    asyncio.run(_verify_irrigation_recommendation())
