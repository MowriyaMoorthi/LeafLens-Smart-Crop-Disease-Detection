from fastapi import APIRouter, Depends, HTTPException, Query, status

from app.config.database import get_database
from app.repositories.farm_repository import FarmRepository
from app.security.dependencies import get_current_user
from app.services.treatment_cost_service import TreatmentCostService

router = APIRouter()


def get_treatment_cost_service(db=Depends(get_database)) -> TreatmentCostService:
    return TreatmentCostService(FarmRepository(db))


@router.get("/{farm_id}")
async def get_treatment_cost_estimate(
    farm_id: str,
    diagnosis_id: str | None = Query(default=None),
    user_id: str = Depends(get_current_user),
    service: TreatmentCostService = Depends(get_treatment_cost_service),
):
    try:
        return await service.get_estimate(user_id, farm_id, diagnosis_id)
    except LookupError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc
    except ValueError as exc:
        raise HTTPException(status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail=str(exc)) from exc
