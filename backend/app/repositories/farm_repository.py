from typing import Any

from bson import ObjectId
from bson.errors import InvalidId
from motor.motor_asyncio import AsyncIOMotorCollection


class FarmRepository:
    def __init__(self, db):
        self.collection: AsyncIOMotorCollection = db.farms

    async def list_for_user(self, user_id: str) -> list[dict[str, Any]]:
        cursor = self.collection.find({"user_id": user_id}).sort(
            "created_at", -1
        )
        return await cursor.to_list(length=100)

    async def find_for_user(self, user_id: str, farm_id: str):
        try:
            object_id = ObjectId(farm_id)
        except (InvalidId, TypeError):
            return None
        return await self.collection.find_one(
            {"_id": object_id, "user_id": user_id}
        )

    async def create(self, farm: dict[str, Any]) -> dict[str, Any]:
        result = await self.collection.insert_one(farm)
        farm["_id"] = result.inserted_id
        return farm

    async def update_for_user(
        self, user_id: str, farm_id: str, update_fields: dict[str, Any]
    ) -> dict[str, Any] | None:
        try:
            object_id = ObjectId(farm_id)
        except (InvalidId, TypeError):
            return None
        result = await self.collection.find_one_and_update(
            {"_id": object_id, "user_id": user_id},
            {"$set": update_fields},
            return_document=True,
        )
        return result

    async def delete_for_user(self, user_id: str, farm_id: str) -> bool:
        try:
            object_id = ObjectId(farm_id)
        except (InvalidId, TypeError):
            return False
        result = await self.collection.delete_one(
            {"_id": object_id, "user_id": user_id}
        )
        return result.deleted_count == 1

    @staticmethod
    def build_document(
        user_id: str,
        name: str,
        location: str,
        crop_name: str,
        crop_variety: str,
        area: float,
        planting_date: str,
        expected_harvest_date: str,
        notes: str | None,
        latitude: float | None = None,
        longitude: float | None = None,
    ) -> dict[str, Any]:
        from app.models.farm import farm_document

        return farm_document(
            user_id=user_id,
            name=name,
            location=location,
            crop_name=crop_name,
            crop_variety=crop_variety,
            area=area,
            planting_date=planting_date,
            expected_harvest_date=expected_harvest_date,
            notes=notes,
            latitude=latitude,
            longitude=longitude,
        )
