from fastapi import APIRouter, Depends

from app.repositories.diagnosis_history_repository import (
    get_user_diagnosis_history,
)
from app.security.dependencies import get_current_user
from app.services.analytics_service import (
    calculate_crop_health_analytics,
)


router = APIRouter(tags=["Crop Health Analytics"])


@router.get("/summary")
async def get_crop_health_analytics(
    user_id: str = Depends(get_current_user),
):
    """
    Generate crop health analytics
    from the current user's diagnosis history.
    """

    documents = await get_user_diagnosis_history(user_id)

    analytics = calculate_crop_health_analytics(
        documents
    )

    return {
        "message": "Crop health analytics retrieved successfully",
        "data": analytics,
    }