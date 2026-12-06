import asyncio

from bson import ObjectId
from httpx import ASGITransport, AsyncClient

from app.config.database import close_mongo_connection, connect_to_mongo, mongodb
from app.main import app
from app.security.dependencies import get_current_user


async def _verify_notification_crud():
    user_id = str(ObjectId())
    other_user_id = str(ObjectId())
    original_overrides = app.dependency_overrides.copy()
    notification_id = None

    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        app.dependency_overrides[get_current_user] = lambda: user_id
        try:
            create_response = await client.post(
                "/api/v1/notifications/",
                json={
                    "title": "Weather risk",
                    "message": "Rain is expected tomorrow.",
                    "notification_type": "weather_alert",
                },
            )
            assert create_response.status_code == 201
            created = create_response.json()
            notification_id = created["id"]
            assert created["is_read"] is False

            list_response = await client.get("/api/v1/notifications/")
            assert list_response.status_code == 200
            assert any(
                notification["id"] == notification_id
                for notification in list_response.json()
            )

            read_response = await client.patch(
                f"/api/v1/notifications/{notification_id}/read"
            )
            assert read_response.status_code == 200
            assert read_response.json()["is_read"] is True

            app.dependency_overrides[get_current_user] = lambda: other_user_id
            assert (
                await client.get(f"/api/v1/notifications/{notification_id}")
            ).status_code == 404
            assert (
                await client.patch(
                    f"/api/v1/notifications/{notification_id}/read"
                )
            ).status_code == 404

            app.dependency_overrides[get_current_user] = lambda: user_id
            assert (
                await client.patch("/api/v1/notifications/read-all")
            ).status_code == 204

            second_response = await client.post(
                "/api/v1/notifications/",
                json={
                    "title": "Farm reminder",
                    "message": "Inspect the irrigation schedule.",
                    "notification_type": "farm_reminder",
                },
            )
            assert second_response.status_code == 201
            second_notification_id = second_response.json()["id"]

            assert (
                await client.delete("/api/v1/notifications/")
            ).status_code == 204
            assert (
                await client.get("/api/v1/notifications/")
            ).json() == []
        finally:
            if notification_id is not None:
                await mongodb.db.notifications.delete_one(
                    {"_id": ObjectId(notification_id)}
                )
            if "second_notification_id" in locals():
                await mongodb.db.notifications.delete_one(
                    {"_id": ObjectId(second_notification_id)}
                )
            app.dependency_overrides.clear()
            app.dependency_overrides.update(original_overrides)


def test_notification_crud_and_user_ownership():
    asyncio.run(connect_to_mongo())
    try:
        asyncio.run(_verify_notification_crud())
    finally:
        asyncio.run(close_mongo_connection())
