from fastapi import APIRouter, Depends, HTTPException, status

from app.config.database import get_database
from app.repositories.farm_repository import FarmRepository
from app.security.dependencies import get_current_user
from app.services.crop_recommendation_service import CropRecommendationService

router = APIRouter()


def get_crop_recommendation_service(db=Depends(get_database)) -> CropRecommendationService:
    return CropRecommendationService(FarmRepository(db))


@router.get("/{farm_id}")
async def get_crop_recommendations(
    farm_id: str,
    user_id: str = Depends(get_current_user),
    service: CropRecommendationService = Depends(get_crop_recommendation_service),
):
    try:
        return await service.get_recommendations(user_id, farm_id)
    except LookupError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail=str(exc)) from exc
