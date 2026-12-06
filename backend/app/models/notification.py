from datetime import datetime, timezone


def notification_document(
    user_id: str,
    title: str,
    message: str,
    notification_type: str,
    is_read: bool = False,
) -> dict:
    now = datetime.now(timezone.utc)
    return {
        "user_id": user_id,
        "title": title,
        "message": message,
        "notification_type": notification_type,
        "is_read": is_read,
        "created_at": now,
        "updated_at": now,
    }
