import inspect
from fastapi import APIRouter, Depends, Header, HTTPException, Query, status

from app.config.database import get_database
from app.repositories.farm_repository import FarmRepository
from app.security.dependencies import get_current_user
from app.services.irrigation_service import IrrigationService
from app.utils.localization import normalize_language

router = APIRouter()


def get_irrigation_service(db=Depends(get_database)) -> IrrigationService:
    return IrrigationService(FarmRepository(db))


@router.get("/recommendation")
async def get_irrigation_recommendation(
    farm_id: str,
    lang: str | None = Query(default=None, description="Preferred language (en, ta, hi)"),
    accept_language: str | None = Header(default=None, alias="Accept-Language"),
    user_id: str = Depends(get_current_user),
    service: IrrigationService = Depends(get_irrigation_service),
):
    effective_lang = normalize_language(lang or accept_language)

    try:
        # Check if service method accepts lang (to support backward-compatible tests and mocks)
        sig = inspect.signature(service.get_recommendation)
        accepts_lang = "lang" in sig.parameters or any(
            p.kind == inspect.Parameter.VAR_KEYWORD for p in sig.parameters.values()
        )
        if accepts_lang:
            return await service.get_recommendation(user_id, farm_id, lang=effective_lang)
        return await service.get_recommendation(user_id, farm_id)
    except LookupError as exc:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=str(exc),
        ) from exc
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        ) from exc
    except Exception as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"Unable to generate irrigation recommendation: {exc}",
        ) from exc
