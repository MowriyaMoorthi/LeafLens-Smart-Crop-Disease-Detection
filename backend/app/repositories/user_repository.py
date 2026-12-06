from bson import ObjectId
from bson.errors import InvalidId

from app.config.database import get_database
from app.models.user import user_document


async def find_user_by_id(user_id: str):
    db = get_database()
    try:
        obj_id = ObjectId(user_id)
    except (InvalidId, TypeError):
        return None
    return await db.users.find_one({"_id": obj_id})


async def find_user_by_email(email: str):
    db = get_database()
    return await db.users.find_one(
        {"email": email.lower().strip()}
    )


async def find_user_by_phone(phone_number: str):
    db = get_database()
    return await db.users.find_one(
        {"phone_number": phone_number}
    )


async def create_user(
    name: str,
    email: str | None = None,
    hashed_password: str | None = None,
    phone_number: str | None = None,
    role: str = "farmer",
):
    db = get_database()

    document = user_document(
        name=name,
        email=email,
        hashed_password=hashed_password,
        phone_number=phone_number,
        role=role,
    )

    result = await db.users.insert_one(document)
    document["_id"] = result.inserted_id

    return document
