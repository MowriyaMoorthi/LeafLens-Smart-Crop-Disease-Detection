import re
from datetime import datetime, timezone
from typing import Any

from bson import ObjectId
from bson.errors import InvalidId
from motor.motor_asyncio import AsyncIOMotorCollection


class ForumRepository:
    def __init__(self, db):
        self.posts_collection: AsyncIOMotorCollection = db.forum_posts
        self.comments_collection: AsyncIOMotorCollection = db.forum_comments

    async def list_posts(
        self,
        crop_category: str | None = None,
        search: str | None = None,
        user_id: str | None = None,
        skip: int = 0,
        limit: int = 50,
    ) -> list[dict[str, Any]]:
        query: dict[str, Any] = {}

        if user_id:
            query["user_id"] = user_id

        if crop_category and crop_category.lower() != "all":
            query["crop_category"] = {
                "$regex": f"^{re.escape(crop_category)}$",
                "$options": "i",
            }

        if search and search.strip():
            escaped = re.escape(search.strip())
            regex = {"$regex": escaped, "$options": "i"}
            query["$or"] = [{"title": regex}, {"description": regex}]

        cursor = self.posts_collection.find(query).sort("created_at", -1).skip(skip).limit(limit)
        return await cursor.to_list(length=limit)

    async def get_post_by_id(self, post_id: str) -> dict[str, Any] | None:
        try:
            oid = ObjectId(post_id)
        except (InvalidId, TypeError):
            return None
        return await self.posts_collection.find_one({"_id": oid})

    async def create_post(self, document: dict[str, Any]) -> dict[str, Any]:
        result = await self.posts_collection.insert_one(document)
        document["_id"] = result.inserted_id
        return document

    async def update_post(
        self,
        post_id: str,
        user_id: str,
        update_fields: dict[str, Any],
    ) -> dict[str, Any] | None:
        try:
            oid = ObjectId(post_id)
        except (InvalidId, TypeError):
            return None

        update_fields["updated_at"] = datetime.now(timezone.utc)
        result = await self.posts_collection.find_one_and_update(
            {"_id": oid, "user_id": user_id},
            {"$set": update_fields},
            return_document=True,
        )
        return result

    async def delete_post(self, post_id: str, user_id: str) -> bool:
        try:
            oid = ObjectId(post_id)
        except (InvalidId, TypeError):
            return False

        result = await self.posts_collection.delete_one({"_id": oid, "user_id": user_id})
        if result.deleted_count == 1:
            # Also clean up associated comments
            await self.comments_collection.delete_many({"post_id": post_id})
            return True
        return False

    async def toggle_like(self, post_id: str, user_id: str) -> tuple[int, bool] | None:
        try:
            oid = ObjectId(post_id)
        except (InvalidId, TypeError):
            return None

        post = await self.posts_collection.find_one({"_id": oid})
        if not post:
            return None

        liked_by = post.get("liked_by", [])
        if user_id in liked_by:
            # Unlike
            updated = await self.posts_collection.find_one_and_update(
                {"_id": oid},
                {
                    "$pull": {"liked_by": user_id},
                    "$inc": {"likes_count": -1},
                },
                return_document=True,
            )
            likes_count = max(0, updated.get("likes_count", 0)) if updated else 0
            if updated and updated.get("likes_count", 0) < 0:
                await self.posts_collection.update_one({"_id": oid}, {"$set": {"likes_count": 0}})
            return likes_count, False
        else:
            # Like
            updated = await self.posts_collection.find_one_and_update(
                {"_id": oid},
                {
                    "$addToSet": {"liked_by": user_id},
                    "$inc": {"likes_count": 1},
                },
                return_document=True,
            )
            likes_count = updated.get("likes_count", 1) if updated else 1
            return likes_count, True

    async def list_comments(
        self,
        post_id: str,
        skip: int = 0,
        limit: int = 100,
    ) -> list[dict[str, Any]]:
        cursor = (
            self.comments_collection.find({"post_id": post_id})
            .sort("created_at", 1)
            .skip(skip)
            .limit(limit)
        )
        return await cursor.to_list(length=limit)

    async def get_comment_by_id(self, comment_id: str) -> dict[str, Any] | None:
        try:
            oid = ObjectId(comment_id)
        except (InvalidId, TypeError):
            return None
        return await self.comments_collection.find_one({"_id": oid})

    async def create_comment(self, document: dict[str, Any]) -> dict[str, Any]:
        result = await self.comments_collection.insert_one(document)
        document["_id"] = result.inserted_id

        # Increment comment count on the post
        try:
            post_oid = ObjectId(document["post_id"])
            await self.posts_collection.update_one(
                {"_id": post_oid},
                {"$inc": {"comments_count": 1}},
            )
        except (InvalidId, TypeError):
            pass

        return document

    async def delete_comment(self, comment_id: str, user_id: str) -> bool:
        try:
            oid = ObjectId(comment_id)
        except (InvalidId, TypeError):
            return False

        comment = await self.comments_collection.find_one({"_id": oid, "user_id": user_id})
        if not comment:
            return False

        del_res = await self.comments_collection.delete_one({"_id": oid})
        if del_res.deleted_count == 1:
            try:
                post_oid = ObjectId(comment["post_id"])
                await self.posts_collection.update_one(
                    {"_id": post_oid},
                    {"$inc": {"comments_count": -1}},
                )
            except (InvalidId, TypeError):
                pass
            return True
        return False

