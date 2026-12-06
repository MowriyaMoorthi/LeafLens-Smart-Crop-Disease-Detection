import asyncio

from bson import ObjectId
from httpx import ASGITransport, AsyncClient

from app.config.database import close_mongo_connection, connect_to_mongo, mongodb
from app.main import app
from app.security.dependencies import get_current_user


async def _verify_farm_crud():
    await connect_to_mongo()
    user_id = str(ObjectId())
    other_user_id = str(ObjectId())
    original_overrides = app.dependency_overrides.copy()
    farm_id = None
    transport = ASGITransport(app=app)

    try:
        async with AsyncClient(transport=transport, base_url="http://test") as client:
            app.dependency_overrides[get_current_user] = lambda: user_id
            try:
                create_response = await client.post(
                    "/api/v1/farms/",
                    json={
                        "name": "Greenfield Farm",
                        "location": "North Field",
                        "crop_name": "Rice",
                        "crop_variety": "Basmati 370",
                        "area": 2.5,
                        "planting_date": "2026-05-01",
                        "expected_harvest_date": "2026-09-30",
                        "notes": "Irrigation scheduled weekly.",
                    },
                )
                assert create_response.status_code == 201
                created = create_response.json()
                farm_id = created["id"]
                assert created["name"] == "Greenfield Farm"
                assert created["crop_name"] == "Rice"

                list_response = await client.get("/api/v1/farms/")
                assert list_response.status_code == 200
                assert any(farm["id"] == farm_id for farm in list_response.json())

                get_response = await client.get(f"/api/v1/farms/{farm_id}")
                assert get_response.status_code == 200
                assert get_response.json()["id"] == farm_id

                update_response = await client.put(
                    f"/api/v1/farms/{farm_id}",
                    json={"name": "Greenfield North", "area": 3.0},
                )
                assert update_response.status_code == 200
                assert update_response.json()["name"] == "Greenfield North"
                assert update_response.json()["area"] == 3.0

                app.dependency_overrides[get_current_user] = lambda: other_user_id
                assert (await client.get(f"/api/v1/farms/{farm_id}")).status_code == 404
                assert (
                    await client.put(
                        f"/api/v1/farms/{farm_id}",
                        json={"area": 4.0},
                    )
                ).status_code == 404

                app.dependency_overrides[get_current_user] = lambda: user_id
                assert (await client.delete(f"/api/v1/farms/{farm_id}")).status_code == 204
                assert (await client.get(f"/api/v1/farms/{farm_id}")).status_code == 404
            finally:
                if farm_id is not None:
                    await mongodb.db.farms.delete_one({"_id": ObjectId(farm_id)})
                app.dependency_overrides.clear()
                app.dependency_overrides.update(original_overrides)
    finally:
        await close_mongo_connection()


def test_farm_crud_and_user_ownership():
    asyncio.run(_verify_farm_crud())
