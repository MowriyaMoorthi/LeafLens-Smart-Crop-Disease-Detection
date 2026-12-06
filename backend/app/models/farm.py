from datetime import datetime, timezone


def farm_document(
    user_id: str,
    name: str,
    location: str,
    crop_name: str,
    crop_variety: str,
    area: float,
    planting_date: str,
    expected_harvest_date: str,
    notes: str | None,
    latitude: float | None = None,
    longitude: float | None = None,
) -> dict:
    return {
        "user_id": user_id,
        "name": name,
        "location": location,
        "crop_name": crop_name,
        "crop_variety": crop_variety,
        "area": area,
        "planting_date": planting_date,
        "expected_harvest_date": expected_harvest_date,
        "notes": notes,
        "latitude": latitude,
        "longitude": longitude,
        "created_at": datetime.now(timezone.utc),
        "updated_at": datetime.now(timezone.utc),
    }
