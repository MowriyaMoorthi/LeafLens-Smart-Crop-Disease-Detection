from typing import Any

from app.models.forum import comment_document, post_document
from app.repositories.forum_repository import ForumRepository
from app.repositories.user_repository import find_user_by_id
from app.schemas.forum import (
    CommentCreate,
    CommentResponse,
    LikeResponse,
    PostCreate,
    PostResponse,
    PostUpdate,
)


class ForumService:
    def __init__(self, repository: ForumRepository):
        self.repository = repository

    async def _resolve_user_name(self, user_id: str) -> str:
        user = await find_user_by_id(user_id)
        if user and user.get("name"):
            return str(user["name"])
        return "Farmer"

    def _to_post_response(self, doc: dict[str, Any], current_user_id: str | None) -> PostResponse:
        post_id = str(doc["_id"])
        post_user_id = str(doc.get("user_id", ""))
        liked_by = doc.get("liked_by", [])
        is_liked = bool(current_user_id and current_user_id in liked_by)
        is_author = bool(current_user_id and current_user_id == post_user_id)

        return PostResponse(
            id=post_id,
            user_id=post_user_id,
            author_name=doc.get("author_name", "Farmer"),
            title=doc.get("title", ""),
            description=doc.get("description", ""),
            crop_category=doc.get("crop_category", "General"),
            likes_count=doc.get("likes_count", 0),
            comments_count=doc.get("comments_count", 0),
            is_liked_by_me=is_liked,
            is_author=is_author,
            created_at=doc["created_at"],
            updated_at=doc.get("updated_at", doc["created_at"]),
        )

    def _to_comment_response(
        self, doc: dict[str, Any], current_user_id: str | None
    ) -> CommentResponse:
        comment_id = str(doc["_id"])
        comment_user_id = str(doc.get("user_id", ""))
        is_author = bool(current_user_id and current_user_id == comment_user_id)

        return CommentResponse(
            id=comment_id,
            post_id=str(doc.get("post_id", "")),
            user_id=comment_user_id,
            author_name=doc.get("author_name", "Farmer"),
            content=doc.get("content", ""),
            is_author=is_author,
            created_at=doc["created_at"],
        )

    async def list_posts(
        self,
        current_user_id: str | None = None,
        crop_category: str | None = None,
        search: str | None = None,
        only_mine: bool = False,
        skip: int = 0,
        limit: int = 50,
    ) -> list[PostResponse]:
        user_id_filter = current_user_id if (only_mine and current_user_id) else None
        docs = await self.repository.list_posts(
            crop_category=crop_category,
            search=search,
            user_id=user_id_filter,
            skip=skip,
            limit=limit,
        )
        return [self._to_post_response(d, current_user_id) for d in docs]

    async def get_post(
        self,
        post_id: str,
        current_user_id: str | None = None,
    ) -> PostResponse | None:
        doc = await self.repository.get_post_by_id(post_id)
        if not doc:
            return None
        return self._to_post_response(doc, current_user_id)

    async def create_post(
        self,
        user_id: str,
        data: PostCreate,
    ) -> PostResponse:
        author_name = await self._resolve_user_name(user_id)
        doc = post_document(
            user_id=user_id,
            author_name=author_name,
            title=data.title,
            description=data.description,
            crop_category=data.crop_category,
        )
        created = await self.repository.create_post(doc)
        return self._to_post_response(created, user_id)

    async def update_post(
        self,
        post_id: str,
        user_id: str,
        data: PostUpdate,
    ) -> tuple[PostResponse | None, str | None]:
        existing = await self.repository.get_post_by_id(post_id)
        if not existing:
            return None, "not_found"

        if str(existing.get("user_id")) != user_id:
            return None, "forbidden"

        update_fields: dict[str, Any] = {}
        if data.title is not None:
            update_fields["title"] = data.title
        if data.description is not None:
            update_fields["description"] = data.description
        if data.crop_category is not None:
            update_fields["crop_category"] = data.crop_category

        if not update_fields:
            return self._to_post_response(existing, user_id), None

        updated = await self.repository.update_post(post_id, user_id, update_fields)
        if not updated:
            return None, "not_found"
        return self._to_post_response(updated, user_id), None

    async def delete_post(self, post_id: str, user_id: str) -> tuple[bool, str | None]:
        existing = await self.repository.get_post_by_id(post_id)
        if not existing:
            return False, "not_found"

        if str(existing.get("user_id")) != user_id:
            return False, "forbidden"

        deleted = await self.repository.delete_post(post_id, user_id)
        return deleted, None

    async def toggle_like(self, post_id: str, user_id: str) -> LikeResponse | None:
        result = await self.repository.toggle_like(post_id, user_id)
        if result is None:
            return None
        likes_count, is_liked = result
        return LikeResponse(post_id=post_id, likes_count=likes_count, is_liked=is_liked)

    async def list_comments(
        self,
        post_id: str,
        current_user_id: str | None = None,
        skip: int = 0,
        limit: int = 100,
    ) -> list[CommentResponse]:
        docs = await self.repository.list_comments(post_id, skip=skip, limit=limit)
        return [self._to_comment_response(d, current_user_id) for d in docs]

    async def create_comment(
        self,
        post_id: str,
        user_id: str,
        data: CommentCreate,
    ) -> tuple[CommentResponse | None, str | None]:
        post = await self.repository.get_post_by_id(post_id)
        if not post:
            return None, "not_found"

        author_name = await self._resolve_user_name(user_id)
        doc = comment_document(
            post_id=post_id,
            user_id=user_id,
            author_name=author_name,
            content=data.content,
        )
        created = await self.repository.create_comment(doc)
        return self._to_comment_response(created, user_id), None

    async def delete_comment(self, comment_id: str, user_id: str) -> tuple[bool, str | None]:
        comment = await self.repository.get_comment_by_id(comment_id)
        if not comment:
            return False, "not_found"

        if str(comment.get("user_id")) != user_id:
            return False, "forbidden"

        deleted = await self.repository.delete_comment(comment_id, user_id)
        return deleted, None

