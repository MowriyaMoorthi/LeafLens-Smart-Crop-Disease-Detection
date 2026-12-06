"""
app/repositories/base_repository.py
--------------------------------------
A generic base class for talking to a single MongoDB collection.

Beginner note:
"Repository pattern" means: instead of scattering raw
`db.some_collection.find_one(...)` calls across route handlers and
services, we put all direct database queries inside small, dedicated
"repository" classes — one per collection (UserRepository,
FarmRepository, etc., added in later modules once those collections'
models exist).

This file is the shared PARENT class all of those will inherit from,
so common operations (find by id, insert, update, delete) are written
ONCE here instead of copy-pasted into every repository.
"""

from typing import Any, Generic, Optional, TypeVar

from bson import ObjectId
from bson.errors import InvalidId
from motor.motor_asyncio import AsyncIOMotorCollection

ModelType = TypeVar("ModelType")


class BaseRepository(Generic[ModelType]):
    def __init__(self, collection: AsyncIOMotorCollection):
        self.collection = collection

    @staticmethod
    def _to_object_id(id_str: str) -> Optional[ObjectId]:
        """
        MongoDB's real ID type is ObjectId, not a plain string. This
        safely converts an incoming string ID into an ObjectId,
        returning None if it's not validly formed (rather than letting
        an invalid string crash the whole request).
        """
        try:
            return ObjectId(id_str)
        except (InvalidId, TypeError):
            return None

    async def find_by_id(self, id_str: str) -> Optional[dict[str, Any]]:
        object_id = self._to_object_id(id_str)
        if object_id is None:
            return None
        return await self.collection.find_one({"_id": object_id})

    async def find_one(self, query: dict[str, Any]) -> Optional[dict[str, Any]]:
        return await self.collection.find_one(query)

    async def find_many(
        self,
        query: dict[str, Any] | None = None,
        skip: int = 0,
        limit: int = 100,
    ) -> list[dict[str, Any]]:
        cursor = self.collection.find(query or {}).skip(skip).limit(limit)
        return await cursor.to_list(length=limit)

    async def insert_one(self, document: dict[str, Any]) -> str:
        """Inserts a document and returns the new document's ID as a string."""
        result = await self.collection.insert_one(document)
        return str(result.inserted_id)

    async def update_by_id(self, id_str: str, update_fields: dict[str, Any]) -> bool:
        """Returns True if a document was actually found and modified."""
        object_id = self._to_object_id(id_str)
        if object_id is None:
            return False
        result = await self.collection.update_one(
            {"_id": object_id}, {"$set": update_fields}
        )
        return result.modified_count > 0

    async def delete_by_id(self, id_str: str) -> bool:
        """Returns True if a document was actually found and deleted."""
        object_id = self._to_object_id(id_str)
        if object_id is None:
            return False
        result = await self.collection.delete_one({"_id": object_id})
        return result.deleted_count > 0

    async def count(self, query: dict[str, Any] | None = None) -> int:
        return await self.collection.count_documents(query or {})