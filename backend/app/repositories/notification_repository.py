from typing import Any

from bson import ObjectId
from bson.errors import InvalidId
from motor.motor_asyncio import AsyncIOMotorCollection


class NotificationRepository:
    def __init__(self, db):
        self.collection: AsyncIOMotorCollection = db.notifications

    async def list_for_user(self, user_id: str) -> list[dict[str, Any]]:
        cursor = self.collection.find({"user_id": user_id}).sort(
            "created_at", -1
        )
        return await cursor.to_list(length=100)

    async def find_for_user(
        self, user_id: str, notification_id: str
    ) -> dict[str, Any] | None:
        try:
            object_id = ObjectId(notification_id)
        except (InvalidId, TypeError):
            return None
        return await self.collection.find_one(
            {"_id": object_id, "user_id": user_id}
        )

    async def create(self, notification: dict[str, Any]) -> dict[str, Any]:
        result = await self.collection.insert_one(notification)
        notification["_id"] = result.inserted_id
        return notification

    async def mark_as_read(
        self, user_id: str, notification_id: str
    ) -> dict[str, Any] | None:
        try:
            object_id = ObjectId(notification_id)
        except (InvalidId, TypeError):
            return None
        return await self.collection.find_one_and_update(
            {"_id": object_id, "user_id": user_id},
            {
                "$set": {
                    "is_read": True,
                    "updated_at": NotificationRepository._now(),
                }
            },
            return_document=True,
        )

    async def mark_all_as_read(self, user_id: str) -> None:
        await self.collection.update_many(
            {"user_id": user_id, "is_read": False},
            {
                "$set": {
                    "is_read": True,
                    "updated_at": NotificationRepository._now(),
                }
            },
        )

    async def delete_for_user(
        self, user_id: str, notification_id: str
    ) -> bool:
        try:
            object_id = ObjectId(notification_id)
        except (InvalidId, TypeError):
            return False
        result = await self.collection.delete_one(
            {"_id": object_id, "user_id": user_id}
        )
        return result.deleted_count == 1

    async def clear_for_user(self, user_id: str) -> None:
        await self.collection.delete_many({"user_id": user_id})

    @staticmethod
    def _now():
        from datetime import datetime, timezone

        return datetime.now(timezone.utc)
