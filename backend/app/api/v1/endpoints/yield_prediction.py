from fastapi import APIRouter, Depends, HTTPException, status

from app.config.database import get_database
from app.repositories.farm_repository import FarmRepository
from app.security.dependencies import get_current_user
from app.services.yield_prediction_service import YieldPredictionService

router = APIRouter()


def get_yield_prediction_service(db=Depends(get_database)) -> YieldPredictionService:
    return YieldPredictionService(FarmRepository(db))


@router.get("/{farm_id}")
async def get_yield_prediction(
    farm_id: str,
    user_id: str = Depends(get_current_user),
    service: YieldPredictionService = Depends(get_yield_prediction_service),
):
    try:
        return await service.get_prediction(user_id, farm_id)
    except LookupError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail=str(exc)) from exc
