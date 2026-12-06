from fastapi import APIRouter, Depends, HTTPException, status

from app.config.database import get_database
from app.repositories.farm_repository import FarmRepository
from app.security.dependencies import get_current_user
from app.services.crop_growth_service import CropGrowthService

router = APIRouter()


def get_crop_growth_service(db=Depends(get_database)) -> CropGrowthService:
    return CropGrowthService(FarmRepository(db))


@router.get("/{farm_id}")
async def get_crop_growth(
    farm_id: str,
    user_id: str = Depends(get_current_user),
    service: CropGrowthService = Depends(get_crop_growth_service),
):
    try:
        return await service.get_growth(user_id, farm_id)
    except LookupError as exc:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=str(exc),
        ) from exc
