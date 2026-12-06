import asyncio
import os
import sys

from app.config.database import close_mongo_connection, connect_to_mongo, mongodb
from app.repositories.user_repository import create_user, find_user_by_email
from app.security.password import hash_password


async def seed_admin(email: str, name: str, password: str):
    await connect_to_mongo()
    existing = await find_user_by_email(email)
    if existing:
        print(f"User with email '{email}' already exists. Updating role to 'admin'...")
        await mongodb.db.users.update_one(
            {"_id": existing["_id"]},
            {"$set": {"role": "admin", "is_active": True}},
        )
        print(f"Successfully promoted user {email} to admin!")
    else:
        hashed = hash_password(password)
        created = await create_user(
            name=name,
            email=email,
            hashed_password=hashed,
            role="admin",
        )
        print(f"Admin user '{created['email']}' created successfully with role 'admin'!")

    await close_mongo_connection()


if __name__ == "__main__":
    if len(sys.argv) < 4:
        print("Usage: python seed_admin.py <email> <name> <password>")
        sys.exit(1)

    admin_email = sys.argv[1]
    admin_name = sys.argv[2]
    admin_password = sys.argv[3]
    asyncio.run(seed_admin(admin_email, admin_name, admin_password))

