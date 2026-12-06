from __future__ import annotations

from datetime import date, datetime
from typing import Any

from app.repositories.farm_repository import FarmRepository


# Approximate stage boundaries within the farm's stated crop duration. These
# are configurable estimates, not validated crop phenology measurements.
DEFAULT_STAGE_PROFILE = (
    ("Seedling", 0.0),
    ("Vegetative", 0.12),
    ("Flowering", 0.40),
    ("Fruiting", 0.60),
    ("Maturity", 0.82),
    ("Harvest Ready", 0.95),
)

STAGE_PROFILES: dict[str, tuple[tuple[str, float], ...]] = {
    "rice": (
        ("Seedling", 0.0),
        ("Vegetative", 0.15),
        ("Flowering", 0.55),
        ("Fruiting", 0.70),
        ("Maturity", 0.88),
        ("Harvest Ready", 0.97),
    ),
    "wheat": (
        ("Seedling", 0.0),
        ("Vegetative", 0.16),
        ("Flowering", 0.52),
        ("Fruiting", 0.68),
        ("Maturity", 0.87),
        ("Harvest Ready", 0.97),
    ),
    "maize": (
        ("Seedling", 0.0),
        ("Vegetative", 0.18),
        ("Flowering", 0.48),
        ("Fruiting", 0.65),
        ("Maturity", 0.86),
        ("Harvest Ready", 0.97),
    ),
    "tomato": (
        ("Seedling", 0.0),
        ("Vegetative", 0.14),
        ("Flowering", 0.42),
        ("Fruiting", 0.58),
        ("Maturity", 0.82),
        ("Harvest Ready", 0.96),
    ),
    "cotton": (
        ("Seedling", 0.0),
        ("Vegetative", 0.18),
        ("Flowering", 0.48),
        ("Fruiting", 0.64),
        ("Maturity", 0.86),
        ("Harvest Ready", 0.97),
    ),
}


class CropGrowthService:
    def __init__(self, repository: FarmRepository):
        self.repository = repository

    async def get_growth(self, user_id: str, farm_id: str) -> dict[str, Any]:
        farm = await self.repository.find_for_user(user_id, farm_id)
        if farm is None:
            raise LookupError("Farm not found")
        return build_growth_summary(farm)


def _parse_date(value: Any) -> date | None:
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    if isinstance(value, str):
        try:
            return date.fromisoformat(value[:10])
        except ValueError:
            return None
    return None


def build_growth_summary(farm: dict[str, Any], today: date | None = None) -> dict[str, Any]:
    current_date = today or date.today()
    planting_date = _parse_date(farm.get("planting_date"))
    harvest_date = _parse_date(farm.get("expected_harvest_date"))
    crop_name = str(farm.get("crop_name") or "Crop").strip() or "Crop"
    profile = STAGE_PROFILES.get(crop_name.casefold(), DEFAULT_STAGE_PROFILE)
    profile_name = crop_name.casefold() if crop_name.casefold() in STAGE_PROFILES else "general"

    result: dict[str, Any] = {
        "farm_id": str(farm.get("_id") or farm.get("id") or ""),
        "farm_name": str(farm.get("name") or "Farm"),
        "crop_name": crop_name,
        "crop_variety": str(farm.get("crop_variety") or "Not provided"),
        "planting_date": planting_date.isoformat() if planting_date else None,
        "expected_harvest_date": harvest_date.isoformat() if harvest_date else None,
        "days_since_planting": None,
        "total_duration_days": None,
        "estimated_days_remaining": None,
        "growth_progress_percent": None,
        "current_growth_stage": None,
        "timeline": [],
        "profile": profile_name,
        "source_note": (
            "Estimated timeline based on farm dates and configurable stage profiles. "
            "It is not a real-time biological measurement or a validated agronomic assessment."
        ),
        "data_note": None,
    }

    if planting_date is None:
        if harvest_date is not None:
            result["estimated_days_remaining"] = max((harvest_date - current_date).days, 0)
            result["data_note"] = (
                "Planting date is unavailable; stage and progress cannot be estimated."
            )
        else:
            result["data_note"] = (
                "Planting and expected harvest dates are unavailable; "
                "stage and progress cannot be estimated."
            )
        return result

    result["days_since_planting"] = max((current_date - planting_date).days, 0)
    if planting_date > current_date:
        result["current_growth_stage"] = "Not planted yet"
        result["estimated_days_remaining"] = (
            max((harvest_date - current_date).days, 0)
            if harvest_date is not None and harvest_date >= planting_date
            else None
        )
        result["growth_progress_percent"] = 0.0
        result["data_note"] = (
            "Planting date is in the future; growth stages will be estimated after planting."
        )

    if harvest_date is None:
        if planting_date <= current_date:
            result["data_note"] = (
                "Expected harvest date is unavailable; elapsed days are shown, "
                "but total duration, stage, progress, and remaining days cannot be estimated."
            )
        return result

    duration = (harvest_date - planting_date).days
    if duration <= 0:
        result["data_note"] = (
            "The expected harvest date must be after the planting date; "
            "growth progress cannot be estimated from these dates."
        )
        result["current_growth_stage"] = None
        result["estimated_days_remaining"] = None
        result["growth_progress_percent"] = None
        return result

    result["total_duration_days"] = duration
    result["estimated_days_remaining"] = max((harvest_date - current_date).days, 0)

    if planting_date <= current_date:
        elapsed_days = (current_date - planting_date).days
        progress = min(max(elapsed_days / duration, 0.0), 1.0)
        result["growth_progress_percent"] = round(progress * 100, 1)
        current_stage_index = max(
            index for index, (_, start) in enumerate(profile) if progress >= start
        )
        result["current_growth_stage"] = profile[current_stage_index][0]
    else:
        current_stage_index = -1

    timeline = []
    for index, (stage, start) in enumerate(profile):
        stage_start_day = round(duration * start)
        timeline.append({
            "stage": stage,
            "start_day": stage_start_day,
            "start_percent": round(start * 100),
            "state": (
                "upcoming"
                if current_stage_index < index
                else "current"
                if current_stage_index == index
                else "completed"
            ),
        })
    result["timeline"] = timeline
    return result
