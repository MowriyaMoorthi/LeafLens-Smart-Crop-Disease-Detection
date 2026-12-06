from datetime import datetime, timezone


def user_document(
    name: str,
    email: str | None = None,
    hashed_password: str | None = None,
    phone_number: str | None = None,
    role: str = "farmer",
) -> dict:
    return {
        "name": name,
        "email": email.lower().strip() if email else None,
        "hashed_password": hashed_password,
        "phone_number": phone_number,
        "role": role,
        "created_at": datetime.now(timezone.utc),
        "is_active": True,
    }
