from app.config.database import get_database
from app.models.diagnosis_history import diagnosis_history_document


async def create_diagnosis_history(
    user_id: str,
    filename: str,
    disease: str,
    confidence: float,
    severity: str,
    health_score: int,
):
    db = get_database()

    document = diagnosis_history_document(
        user_id=user_id,
        filename=filename,
        disease=disease,
        confidence=confidence,
        severity=severity,
        health_score=health_score,
    )

    result = await db.diagnosis_history.insert_one(document)
    document["_id"] = result.inserted_id

    return document


async def get_user_diagnosis_history(user_id: str):
    db = get_database()

    cursor = (
        db.diagnosis_history
        .find({"user_id": user_id})
        .sort("created_at", -1)
    )

    return await cursor.to_list(length=50)