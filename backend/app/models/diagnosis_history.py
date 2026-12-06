from datetime import datetime, timezone


def diagnosis_history_document(
    user_id: str,
    filename: str,
    disease: str,
    confidence: float,
    severity: str,
    health_score: int,
) -> dict:
    return {
        "user_id": user_id,
        "filename": filename,
        "disease": disease,
        "confidence": confidence,
        "severity": severity,
        "health_score": health_score,
        "created_at": datetime.now(timezone.utc),
    }
