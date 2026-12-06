import asyncio
from bson import ObjectId
from httpx import ASGITransport, AsyncClient

from app.config.database import close_mongo_connection, connect_to_mongo, mongodb
from app.main import app
from app.security.dependencies import get_current_user


async def _verify_qr_code_api():
    await connect_to_mongo()
    user_id = str(ObjectId())
    other_user_id = str(ObjectId())
    original_overrides = app.dependency_overrides.copy()
    farm_id = None
    diagnosis_id = None
    transport = ASGITransport(app=app)

    try:
        async with AsyncClient(transport=transport, base_url="http://test") as client:
            app.dependency_overrides[get_current_user] = lambda: user_id

            try:
                # 1. Setup a test farm
                farm_resp = await client.post(
                    "/api/v1/farms/",
                    json={
                        "name": "Sunrise Organic Farm",
                        "location": "Sector 4B",
                        "crop_name": "Tomato",
                        "crop_variety": "Roma",
                        "area": 1.8,
                        "planting_date": "2026-05-01",
                        "expected_harvest_date": "2026-09-30",
                    },
                )
                assert farm_resp.status_code == 201, farm_resp.text
                farm_id = farm_resp.json()["id"]

                # 2. Setup a test diagnosis report
                diag_resp = await client.post(
                    "/api/v1/history/",
                    json={
                        "filename": "tomato_early_blight.jpg",
                        "disease": "Tomato___Early_blight",
                        "confidence": 94.5,
                        "severity": "Moderate",
                        "health_score": 65,
                    },
                )
                assert diag_resp.status_code == 201, diag_resp.text
                diagnosis_id = diag_resp.json()["id"]

                # 3. Generate QR for Farm
                gen_farm_resp = await client.get(
                    f"/api/v1/qr/generate?type=farm&target_id={farm_id}"
                )
                assert gen_farm_resp.status_code == 200, gen_farm_resp.text
                farm_qr_data = gen_farm_resp.json()
                assert farm_qr_data["type"] == "farm"
                assert farm_qr_data["target_id"] == farm_id
                assert farm_qr_data["qr_data"] == f"leaflens://qr?type=farm&id={farm_id}"
                assert "Sunrise Organic Farm" in farm_qr_data["title"]

                # 4. Generate QR for Diagnosis
                gen_diag_resp = await client.get(
                    f"/api/v1/qr/generate?type=diagnosis&target_id={diagnosis_id}"
                )
                assert gen_diag_resp.status_code == 200, gen_diag_resp.text
                diag_qr_data = gen_diag_resp.json()
                assert diag_qr_data["type"] == "diagnosis"
                assert diag_qr_data["target_id"] == diagnosis_id
                assert diag_qr_data["qr_data"] == f"leaflens://qr?type=diagnosis&id={diagnosis_id}"

                # 5. Resolve QR for Farm
                resolve_farm_resp = await client.post(
                    "/api/v1/qr/resolve",
                    json={"qr_content": farm_qr_data["qr_data"]},
                )
                assert resolve_farm_resp.status_code == 200, resolve_farm_resp.text
                resolved_farm = resolve_farm_resp.json()
                assert resolved_farm["is_valid"] is True
                assert resolved_farm["type"] == "farm"
                assert resolved_farm["target_id"] == farm_id
                assert resolved_farm["details"]["name"] == "Sunrise Organic Farm"

                # Also test JSON format resolution
                json_qr = f'{{"type": "farm", "id": "{farm_id}"}}'
                resolve_json_resp = await client.post(
                    "/api/v1/qr/resolve",
                    json={"qr_content": json_qr},
                )
                assert resolve_json_resp.status_code == 200
                assert resolve_json_resp.json()["target_id"] == farm_id

                # 6. Resolve QR for Diagnosis
                resolve_diag_resp = await client.post(
                    "/api/v1/qr/resolve",
                    json={"qr_content": diag_qr_data["qr_data"]},
                )
                assert resolve_diag_resp.status_code == 200, resolve_diag_resp.text
                resolved_diag = resolve_diag_resp.json()
                assert resolved_diag["is_valid"] is True
                assert resolved_diag["type"] == "diagnosis"
                assert resolved_diag["target_id"] == diagnosis_id

                # 7. Authorization: Other user tries to access this user's QR
                app.dependency_overrides[get_current_user] = lambda: other_user_id

                # Other user tries to generate QR for user's farm -> 403
                other_gen_resp = await client.get(
                    f"/api/v1/qr/generate?type=farm&target_id={farm_id}"
                )
                assert other_gen_resp.status_code == 403

                # Other user scans user's farm QR -> 403 (protects private farm data)
                other_resolve_farm = await client.post(
                    "/api/v1/qr/resolve",
                    json={"qr_content": farm_qr_data["qr_data"]},
                )
                assert other_resolve_farm.status_code == 403

                # Other user scans user's diagnosis QR -> 403
                other_resolve_diag = await client.post(
                    "/api/v1/qr/resolve",
                    json={"qr_content": diag_qr_data["qr_data"]},
                )
                assert other_resolve_diag.status_code == 403

                # 8. Invalid & Non-existent links
                app.dependency_overrides[get_current_user] = lambda: user_id

                # Non-existent farm
                fake_id = str(ObjectId())
                fake_resolve = await client.post(
                    "/api/v1/qr/resolve",
                    json={"qr_content": f"leaflens://qr?type=farm&id={fake_id}"},
                )
                assert fake_resolve.status_code == 404

                # Malformed QR content
                bad_resolve = await client.post(
                    "/api/v1/qr/resolve",
                    json={"qr_content": "some_random_unsupported_qr_code"},
                )
                assert bad_resolve.status_code == 400

            finally:
                if farm_id:
                    await mongodb.db.farms.delete_one({"_id": ObjectId(farm_id)})
                if diagnosis_id:
                    await mongodb.db.diagnosis_history.delete_one({"_id": ObjectId(diagnosis_id)})
                app.dependency_overrides.clear()
                app.dependency_overrides.update(original_overrides)
    finally:
        await close_mongo_connection()


def test_qr_code_api():
    asyncio.run(_verify_qr_code_api())
