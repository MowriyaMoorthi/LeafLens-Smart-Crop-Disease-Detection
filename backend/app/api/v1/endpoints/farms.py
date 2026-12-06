from fastapi import APIRouter, Depends, HTTPException, status

from app.config.database import get_database
from app.repositories.farm_repository import FarmRepository
from app.schemas.farm import FarmCreate, FarmResponse, FarmUpdate
from app.security.dependencies import get_current_user
from app.services.farm_service import FarmService

router = APIRouter()


def get_farm_service(db=Depends(get_database)) -> FarmService:
    return FarmService(FarmRepository(db))


def farm_response(document: dict) -> FarmResponse:
    return FarmResponse(
        id=str(document["_id"]),
        name=document["name"],
        location=document["location"],
        crop_name=document["crop_name"],
        crop_variety=document["crop_variety"],
        area=document["area"],
        planting_date=document.get("planting_date"),
        expected_harvest_date=document.get("expected_harvest_date"),
        notes=document["notes"],
        latitude=document.get("latitude"),
        longitude=document.get("longitude"),
        created_at=document["created_at"],
        updated_at=document["updated_at"],
    )


@router.get("/", response_model=list[FarmResponse])
async def list_farms(
    user_id: str = Depends(get_current_user),
    service: FarmService = Depends(get_farm_service),
):
    documents = await service.list_farms(user_id)
    return [farm_response(document) for document in documents]


@router.post("/", response_model=FarmResponse, status_code=status.HTTP_201_CREATED)
async def create_farm(
    farm: FarmCreate,
    user_id: str = Depends(get_current_user),
    service: FarmService = Depends(get_farm_service),
):
    document = await service.create_farm(user_id, farm)
    return farm_response(document)


@router.get("/{farm_id}", response_model=FarmResponse)
async def get_farm(
    farm_id: str,
    user_id: str = Depends(get_current_user),
    service: FarmService = Depends(get_farm_service),
):
    document = await service.get_farm(user_id, farm_id)
    if document is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Farm not found")
    return farm_response(document)


@router.put("/{farm_id}", response_model=FarmResponse)
async def update_farm(
    farm_id: str,
    farm: FarmUpdate,
    user_id: str = Depends(get_current_user),
    service: FarmService = Depends(get_farm_service),
):
    document = await service.update_farm(user_id, farm_id, farm)
    if document is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Farm not found")
    return farm_response(document)


@router.delete("/{farm_id}", status_code=status.HTTP_204_NO_CONTENT)
async def delete_farm(
    farm_id: str,
    user_id: str = Depends(get_current_user),
    service: FarmService = Depends(get_farm_service),
):
    deleted = await service.delete_farm(user_id, farm_id)
    if not deleted:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Farm not found")
