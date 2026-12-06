import asyncio
from bson import ObjectId
from httpx import ASGITransport, AsyncClient

from app.config.database import close_mongo_connection, connect_to_mongo, mongodb
from app.main import app
from app.security.jwt import create_access_token


async def _run_admin_tests():
    await connect_to_mongo()
    transport = ASGITransport(app=app)

    async with AsyncClient(transport=transport, base_url="http://test") as client:
        # Create standard farmer
        farmer_res = await mongodb.db.users.insert_one(
            {
                "name": "Standard Farmer",
                "email": "farmer_test@leaflens.app",
                "role": "farmer",
                "is_active": True,
            }
        )
        farmer_id = str(farmer_res.inserted_id)
        farmer_token = create_access_token(farmer_id)

        # 1. Unauthenticated request to admin stats
        unauth_res = await client.get("/api/v1/admin/stats")
        assert unauth_res.status_code in [401, 403]

        # 2. Ordinary farmer forbidden from accessing admin endpoints
        forbidden_res = await client.get(
            "/api/v1/admin/stats",
            headers={"Authorization": f"Bearer {farmer_token}"},
        )
        assert forbidden_res.status_code == 403
        assert "Admin privileges required" in forbidden_res.json()["detail"]

        # Create admin user
        admin_res = await mongodb.db.users.insert_one(
            {
                "name": "Super Admin",
                "email": "admin_test@leaflens.app",
                "role": "admin",
                "is_active": True,
            }
        )
        admin_id = str(admin_res.inserted_id)
        admin_token = create_access_token(admin_id)

        # 3. Admin successfully accesses stats
        stats_res = await client.get(
            "/api/v1/admin/stats",
            headers={"Authorization": f"Bearer {admin_token}"},
        )
        assert stats_res.status_code == 200
        data = stats_res.json()
        assert "total_users" in data
        assert "system_health" in data

        # 4. Admin lists users
        users_res = await client.get(
            "/api/v1/admin/users",
            headers={"Authorization": f"Bearer {admin_token}"},
        )
        assert users_res.status_code == 200
        assert "users" in users_res.json()

        # Clean up test users
        await mongodb.db.users.delete_many(
            {"_id": {"$in": [farmer_res.inserted_id, admin_res.inserted_id]}}
        )

    await close_mongo_connection()


def test_admin_api():
    asyncio.run(_run_admin_tests())
