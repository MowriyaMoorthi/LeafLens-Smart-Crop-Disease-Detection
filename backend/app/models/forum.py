from datetime import datetime, timezone
from typing import Any


def post_document(
    user_id: str,
    author_name: str,
    title: str,
    description: str,
    crop_category: str,
) -> dict[str, Any]:
    now = datetime.now(timezone.utc)
    return {
        "user_id": user_id,
        "author_name": author_name,
        "title": title.strip(),
        "description": description.strip(),
        "crop_category": crop_category.strip(),
        "likes_count": 0,
        "liked_by": [],
        "comments_count": 0,
        "created_at": now,
        "updated_at": now,
    }


def comment_document(
    post_id: str,
    user_id: str,
    author_name: str,
    content: str,
) -> dict[str, Any]:
    return {
        "post_id": post_id,
        "user_id": user_id,
        "author_name": author_name,
        "content": content.strip(),
        "created_at": datetime.now(timezone.utc),
    }

