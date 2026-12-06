from datetime import date, datetime

from pydantic import BaseModel, Field, field_validator


class FarmCreate(BaseModel):
    name: str = Field(min_length=1, max_length=120)
    location: str = Field(min_length=1, max_length=160)
    crop_name: str = Field(min_length=1, max_length=120)
    crop_variety: str = Field(min_length=1, max_length=120)
    area: float = Field(gt=0)
    planting_date: date
    expected_harvest_date: date
    notes: str | None = Field(default=None, max_length=2000)
    latitude: float | None = Field(default=None, ge=-90, le=90)
    longitude: float | None = Field(default=None, ge=-180, le=180)

    @field_validator("notes")
    @classmethod
    def validate_notes(cls, value: str | None) -> str | None:
        return value.strip() if value is not None else None

    @field_validator("expected_harvest_date")
    @classmethod
    def validate_harvest_date(cls, value: date, info) -> date:
        planting_date = info.data.get("planting_date")
        if planting_date is not None and value < planting_date:
            raise ValueError("Expected harvest date cannot precede planting date")
        return value


class FarmUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=1, max_length=120)
    location: str | None = Field(default=None, min_length=1, max_length=160)
    crop_name: str | None = Field(default=None, min_length=1, max_length=120)
    crop_variety: str | None = Field(default=None, min_length=1, max_length=120)
    area: float | None = Field(default=None, gt=0)
    planting_date: date | None = None
    expected_harvest_date: date | None = None
    notes: str | None = Field(default=None, max_length=2000)
    latitude: float | None = Field(default=None, ge=-90, le=90)
    longitude: float | None = Field(default=None, ge=-180, le=180)

    @field_validator("notes")
    @classmethod
    def validate_notes(cls, value: str | None) -> str | None:
        return value.strip() if value is not None else None

    @field_validator("expected_harvest_date")
    @classmethod
    def validate_harvest_date(cls, value: date | None, info) -> date | None:
        planting_date = info.data.get("planting_date")
        if value is not None and planting_date is not None and value < planting_date:
            raise ValueError("Expected harvest date cannot precede planting date")
        return value


class FarmResponse(BaseModel):
    id: str
    name: str
    location: str
    crop_name: str
    crop_variety: str
    area: float
    planting_date: date | None
    expected_harvest_date: date | None
    notes: str | None
    latitude: float | None = None
    longitude: float | None = None
    created_at: datetime
    updated_at: datetime
