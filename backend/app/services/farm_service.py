from datetime import datetime, timezone
from typing import Any

from app.repositories.farm_repository import FarmRepository
from app.schemas.farm import FarmCreate, FarmUpdate


class FarmService:
    def __init__(self, repository: FarmRepository):
        self.repository = repository

    async def list_farms(self, user_id: str) -> list[dict[str, Any]]:
        return await self.repository.list_for_user(user_id)

    async def get_farm(self, user_id: str, farm_id: str) -> dict[str, Any] | None:
        return await self.repository.find_for_user(user_id, farm_id)

    async def create_farm(self, user_id: str, farm: FarmCreate):
        document = self.repository.build_document(
            user_id=user_id,
            name=farm.name.strip(),
            location=farm.location.strip(),
            crop_name=farm.crop_name.strip(),
            crop_variety=farm.crop_variety.strip(),
            area=farm.area,
            planting_date=farm.planting_date.isoformat(),
            expected_harvest_date=farm.expected_harvest_date.isoformat(),
            notes=farm.notes.strip() if farm.notes else None,
        )
        return await self.repository.create(document)

    async def update_farm(
        self, user_id: str, farm_id: str, farm: FarmUpdate
    ) -> dict[str, Any] | None:
        update_fields: dict[str, Any] = {
            "updated_at": datetime.now(timezone.utc),
        }
        if farm.name is not None:
            update_fields["name"] = farm.name.strip()
        if farm.location is not None:
            update_fields["location"] = farm.location.strip()
        if farm.crop_name is not None:
            update_fields["crop_name"] = farm.crop_name.strip()
        if farm.crop_variety is not None:
            update_fields["crop_variety"] = farm.crop_variety.strip()
        if farm.area is not None:
            update_fields["area"] = farm.area
        if farm.planting_date is not None:
            update_fields["planting_date"] = farm.planting_date.isoformat()
        if farm.expected_harvest_date is not None:
            update_fields["expected_harvest_date"] = (
                farm.expected_harvest_date.isoformat()
            )
        if farm.notes is not None:
            update_fields["notes"] = farm.notes.strip() or None
        return await self.repository.update_for_user(
            user_id, farm_id, update_fields
        )

    async def delete_farm(self, user_id: str, farm_id: str) -> bool:
        return await self.repository.delete_for_user(user_id, farm_id)
