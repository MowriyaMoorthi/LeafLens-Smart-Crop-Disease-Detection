"""Transparent, replaceable yield-estimation baseline.

There is no validated yield ML model or project-owned yield dataset in this
repository.  This service deliberately uses no crop-specific yield claims;
replace ``_build_prediction`` with a validated model adapter when one exists.
"""

from __future__ import annotations

from collections.abc import Awaitable, Callable
from datetime import date
from typing import Any

from app.repositories.farm_repository import FarmRepository
from app.services.crop_growth_service import build_growth_summary
from app.services.weather_service import get_weather, resolve_location_coordinates

# The farm form records area in acres.  This is a generic planning reference,
# not a crop-specific agronomic yield assumption or an ML model output.
GENERIC_REFERENCE_TONNES_PER_ACRE = 1.0


class YieldPredictionService:
    def __init__(
        self,
        repository: FarmRepository,
        weather_fetcher: Callable[[float, float], Awaitable[dict[str, Any]]] = get_weather,
        coordinate_resolver: Callable[[str], Awaitable[tuple[float, float]]] = resolve_location_coordinates,
    ):
        self.repository = repository
        self._weather_fetcher = weather_fetcher
        self._coordinate_resolver = coordinate_resolver

    async def get_prediction(self, user_id: str, farm_id: str) -> dict[str, Any]:
        farm = await self.repository.find_for_user(user_id, farm_id)
        if farm is None:
            raise LookupError("Farm not found")

        growth = build_growth_summary(farm)
        weather, weather_note = await self._load_weather(farm)
        return self._build_prediction(farm, growth, weather, weather_note)

    async def _load_weather(self, farm: dict[str, Any]) -> tuple[dict[str, Any] | None, str | None]:
        try:
            location = str(farm.get("location") or "").strip()
            latitude, longitude = await self._coordinate_resolver(location)
            return await self._weather_fetcher(latitude, longitude), None
        except Exception as exc:  # A forecast should not prevent a farm estimate.
            return None, f"Live weather was unavailable and was not applied: {exc}"

    def _build_prediction(
        self,
        farm: dict[str, Any],
        growth: dict[str, Any],
        weather: dict[str, Any] | None,
        weather_note: str | None,
    ) -> dict[str, Any]:
        area = self._positive_number(farm.get("area"))
        if area is None:
            raise ValueError("Farm area must be greater than zero for a yield estimate.")

        factors: list[dict[str, str]] = [
            {
                "name": "Farm area",
                "impact": "positive",
                "detail": f"{area:.2f} acres is used directly in the estimate.",
            },
            {
                "name": "Crop type",
                "impact": "neutral",
                "detail": (
                    f"{str(farm.get('crop_name') or 'Crop').strip()} is shown for context. "
                    "No crop-specific yield rate is applied because none is validated in this project."
                ),
            },
        ]

        multiplier = 1.0
        progress = self._number(growth.get("growth_progress_percent"))
        stage = growth.get("current_growth_stage") or "Unavailable"
        if progress is None:
            multiplier *= 0.90
            factors.append({
                "name": "Growth progress",
                "impact": "negative",
                "detail": "Growth timing is unavailable, so the baseline is conservatively reduced.",
            })
        elif progress < 25:
            multiplier *= 0.90
            factors.append({
                "name": "Growth progress",
                "impact": "negative",
                "detail": f"The crop is at {progress:.1f}% scheduled progress ({stage}); the estimate is preliminary.",
            })
        else:
            factors.append({
                "name": "Growth progress",
                "impact": "positive",
                "detail": f"The crop is at {progress:.1f}% scheduled progress ({stage}), informing the farm timeline.",
            })

        weather_summary = self._apply_weather_factor(weather, factors)
        multiplier *= weather_summary["multiplier"]
        if weather_note:
            factors.append({"name": "Weather conditions", "impact": "neutral", "detail": weather_note})

        estimated_yield = max(0.0, area * GENERIC_REFERENCE_TONNES_PER_ACRE * multiplier)
        has_limited_data = progress is None or weather is None
        harvest_date = growth.get("expected_harvest_date")
        harvest_period = (
            f"Around {harvest_date} (from the farm plan)" if harvest_date else "Not provided"
        )

        return {
            "farm_id": str(farm.get("_id") or farm.get("id") or ""),
            "farm_name": str(farm.get("name") or "Farm").strip() or "Farm",
            "crop_name": str(farm.get("crop_name") or "Crop").strip() or "Crop",
            "farm_area_acres": round(area, 2),
            "planting_date": growth.get("planting_date"),
            "current_growth_stage": stage,
            "growth_progress_percent": progress,
            "estimated_yield": round(estimated_yield, 2),
            "yield_unit": "tonnes",
            "expected_harvest_period": harvest_period,
            "estimation_status": "Baseline prediction with limited data" if has_limited_data else "Baseline prediction",
            "prediction_type": "baseline_rule_based",
            "factors": factors,
            "weather": weather_summary["display"],
            "method_note": (
                "Estimated Yield is a transparent baseline, not a trained ML prediction. "
                "It uses farm area, planned growth timing, and available live weather; "
                "replace it with a validated yield model when training data is available."
            ),
        }

    def _apply_weather_factor(self, weather: dict[str, Any] | None, factors: list[dict[str, str]]) -> dict[str, Any]:
        if weather is None:
            return {"multiplier": 1.0, "display": {"available": False}}
        current = weather.get("current") or {}
        hourly = weather.get("hourly") or {}
        temperature = self._number(current.get("temperature"))
        rainfall = sum(
            value for value in (self._number(item) for item in (hourly.get("rain") or [])[:24]) if value is not None
        )
        multiplier = 1.0
        if temperature is not None and (temperature < 10 or temperature > 35):
            multiplier *= 0.92
            factors.append({"name": "Temperature", "impact": "negative", "detail": f"Current temperature is {temperature:.1f}°C, outside the baseline comfort band."})
        elif temperature is not None:
            factors.append({"name": "Temperature", "impact": "positive", "detail": f"Current temperature is {temperature:.1f}°C, within the baseline comfort band."})
        else:
            factors.append({"name": "Temperature", "impact": "neutral", "detail": "Current temperature was unavailable."})
        if rainfall == 0:
            multiplier *= 0.95
            factors.append({"name": "Rainfall", "impact": "negative", "detail": "No rainfall is forecast in the next 24 hours."})
        elif rainfall > 40:
            multiplier *= 0.93
            factors.append({"name": "Rainfall", "impact": "negative", "detail": f"{rainfall:.1f} mm is forecast in the next 24 hours; heavy rain may affect yield."})
        else:
            factors.append({"name": "Rainfall", "impact": "positive", "detail": f"{rainfall:.1f} mm is forecast in the next 24 hours."})
        return {"multiplier": multiplier, "display": {"available": True, "temperature_c": temperature, "forecast_rainfall_mm": round(rainfall, 1)}}

    @staticmethod
    def _number(value: Any) -> float | None:
        try:
            return float(value) if value is not None else None
        except (TypeError, ValueError):
            return None

    def _positive_number(self, value: Any) -> float | None:
        number = self._number(value)
        return number if number is not None and number > 0 else None
