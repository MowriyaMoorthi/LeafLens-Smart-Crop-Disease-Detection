"""
app/config/database.py
-------------------------
Manages the connection to MongoDB using Motor (the async MongoDB
driver that works with FastAPI's async routes).

Beginner note:
We create ONE client when the app starts (wired into main.py's
lifespan function) and reuse it for every request, instead of opening
a brand new database connection every single time a route runs, which
would be slow and wasteful.
"""

import logging

from motor.motor_asyncio import AsyncIOMotorClient

from app.config.settings import settings

logger = logging.getLogger("app")


class MongoDB:
    """A tiny wrapper holding the active client/database reference."""
    client: AsyncIOMotorClient | None = None
    db = None


mongodb = MongoDB()


async def connect_to_mongo() -> None:
    """Called once when the app starts. Opens the connection pool."""
    mongodb.client = AsyncIOMotorClient(settings.MONGO_URI)
    mongodb.db = mongodb.client[settings.MONGO_DB_NAME]
    logger.info("Connected to MongoDB database: %s", settings.MONGO_DB_NAME)


async def close_mongo_connection() -> None:
    """Called once when the app shuts down. Cleanly closes the connection pool."""
    if mongodb.client:
        mongodb.client.close()
        logger.info("MongoDB connection closed")


def get_database():
    """
    Dependency-injection helper. Any API route/repository that needs
    database access does:

        from app.config.database import get_database
        async def some_route(db = Depends(get_database)):
            await db.users.find_one(...)
    """
    return mongodb.db


async def ping_database() -> bool:
    """
    Sends a lightweight 'ping' command to MongoDB to confirm the
    connection is genuinely alive — used by the /health endpoint so it
    reports REAL database connectivity, not just "the app process is
    running" (which says nothing about whether the database is
    reachable).
    """
    if mongodb.client is None:
        return False
    try:
        await mongodb.client.admin.command("ping")
        return True
    except Exception:
        logger.exception("MongoDB ping failed")
        return False