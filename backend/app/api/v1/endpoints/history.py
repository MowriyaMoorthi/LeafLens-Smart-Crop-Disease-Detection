from fastapi import APIRouter, Depends, status

from app.repositories.diagnosis_history_repository import (
    create_diagnosis_history,
    get_user_diagnosis_history,
)
from app.schemas.diagnosis_history import (
    DiagnosisHistoryCreate,
    DiagnosisHistoryResponse,
)
from app.security.dependencies import get_current_user


router = APIRouter()


@router.post(
    "/",
    response_model=DiagnosisHistoryResponse,
    status_code=status.HTTP_201_CREATED,
)
async def save_diagnosis_history(
    history: DiagnosisHistoryCreate,
    user_id: str = Depends(get_current_user),
):
    document = await create_diagnosis_history(
        user_id=user_id,
        filename=history.filename,
        disease=history.disease,
        confidence=history.confidence,
        severity=history.severity,
        health_score=history.health_score,
    )

    return DiagnosisHistoryResponse(
        id=str(document["_id"]),
        filename=document["filename"],
        disease=document["disease"],
        confidence=document["confidence"],
        severity=document["severity"],
        health_score=document["health_score"],
        created_at=document["created_at"],
    )


@router.get(
    "/",
    response_model=list[DiagnosisHistoryResponse],
)
async def get_diagnosis_history(
    user_id: str = Depends(get_current_user),
):
    documents = await get_user_diagnosis_history(user_id)

    return [
        DiagnosisHistoryResponse(
            id=str(document["_id"]),
            filename=document["filename"],
            disease=document["disease"],
            confidence=document["confidence"],
            severity=document["severity"],
            health_score=document["health_score"],
            created_at=document["created_at"],
        )
        for document in documents
    ]