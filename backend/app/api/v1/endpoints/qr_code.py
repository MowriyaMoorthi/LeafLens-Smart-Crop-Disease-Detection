from fastapi import APIRouter, Depends, Query

from app.config.database import get_database
from app.schemas.qr_code import (
    QrPayloadResponse,
    QrResolveRequest,
    QrResolveResponse,
)
from app.security.dependencies import get_current_user
from app.services.qr_service import QrService

router = APIRouter()


def get_qr_service(db=Depends(get_database)) -> QrService:
    return QrService(db)


@router.get("/generate", response_model=QrPayloadResponse)
async def generate_qr(
    type: str = Query(..., description="Type of entity: farm or diagnosis"),
    target_id: str = Query(..., description="Entity ID"),
    user_id: str = Depends(get_current_user),
    service: QrService = Depends(get_qr_service),
):
    return await service.generate_qr_data(
        user_id=user_id,
        qr_type=type,
        target_id=target_id,
    )


@router.post("/resolve", response_model=QrResolveResponse)
async def resolve_qr(
    request: QrResolveRequest,
    user_id: str = Depends(get_current_user),
    service: QrService = Depends(get_qr_service),
):
    return await service.resolve_qr_content(
        user_id=user_id,
        qr_content=request.qr_content,
    )

