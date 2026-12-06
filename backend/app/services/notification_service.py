from datetime import datetime, timezone
from typing import Any

from app.repositories.notification_repository import NotificationRepository
from app.schemas.notification import NotificationCreate


class NotificationService:
    def __init__(self, repository: NotificationRepository):
        self.repository = repository

    async def list_notifications(
        self, user_id: str
    ) -> list[dict[str, Any]]:
        return await self.repository.list_for_user(user_id)

    async def get_notification(
        self, user_id: str, notification_id: str
    ) -> dict[str, Any] | None:
        return await self.repository.find_for_user(user_id, notification_id)

    async def create_notification(
        self, user_id: str, notification: NotificationCreate
    ) -> dict[str, Any]:
        document = {
            "user_id": user_id,
            "title": notification.title.strip(),
            "message": notification.message.strip(),
            "notification_type": notification.notification_type,
            "is_read": False,
            "created_at": datetime.now(timezone.utc),
            "updated_at": datetime.now(timezone.utc),
        }
        return await self.repository.create(document)

    async def mark_as_read(
        self, user_id: str, notification_id: str
    ) -> dict[str, Any] | None:
        return await self.repository.mark_as_read(user_id, notification_id)

    async def mark_all_as_read(self, user_id: str) -> None:
        await self.repository.mark_all_as_read(user_id)

    async def delete_notification(
        self, user_id: str, notification_id: str
    ) -> bool:
        return await self.repository.delete_for_user(user_id, notification_id)

    async def clear_notifications(self, user_id: str) -> None:
        await self.repository.clear_for_user(user_id)
