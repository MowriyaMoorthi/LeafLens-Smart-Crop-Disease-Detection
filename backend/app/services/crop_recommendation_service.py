"""Location-aware, rule-based crop recommendation service."""

from __future__ import annotations

from collections.abc import Awaitable, Callable
from datetime import date
from typing import Any

from app.repositories.farm_repository import FarmRepository
from app.services.crop_recommendation_config import CROP_RECOMMENDATION_CONFIG
from app.services.weather_service import get_weather, resolve_location_coordinates


class CropRecommendationService:
    def __init__(
        self,
        repository: FarmRepository,
        weather_fetcher: Callable[[float, float], Awaitable[dict[str, Any]]] = get_weather,
        coordinate_resolver: Callable[[str], Awaitable[tuple[float, float]]] = resolve_location_coordinates,
    ):
        self.repository = repository
        self._weather_fetcher = weather_fetcher
        self._coordinate_resolver = coordinate_resolver

    async def get_recommendations(self, user_id: str, farm_id: str) -> dict[str, Any]:
        farm = await self.repository.find_for_user(user_id, farm_id)
        if farm is None:
            raise LookupError("Farm not found")

        location = str(farm.get("location") or "").strip()
        if not location:
            raise ValueError("A saved farm location is required for crop recommendations.")

        weather, weather_note = await self._load_weather(location)
        return self._build_response(farm, weather, weather_note)

    async def _load_weather(self, location: str) -> tuple[dict[str, Any] | None, str | None]:
        try:
            latitude, longitude = await self._coordinate_resolver(location)
            return await self._weather_fetcher(latitude, longitude), None
        except Exception as exc:
            return None, f"Live weather was unavailable and was not used: {exc}"

    def _build_response(
        self,
        farm: dict[str, Any],
        weather: dict[str, Any] | None,
        weather_note: str | None,
    ) -> dict[str, Any]:
        current_month = date.today().month
        temperature = self._number((weather or {}).get("current", {}).get("temperature"))
        rainfall = self._forecast_rainfall(weather)
        recommendations = [
            self._score_crop(crop, current_month, temperature, rainfall)
            for crop in CROP_RECOMMENDATION_CONFIG
        ]
        recommendations.sort(key=lambda item: item["suitability_score"], reverse=True)

        return {
            "farm_id": str(farm.get("_id") or farm.get("id") or ""),
            "farm_name": str(farm.get("name") or "Farm").strip() or "Farm",
            "farm_location": str(farm.get("location") or "").strip(),
            "recommendation_type": "smart_crop_recommendation_rule_based",
            "estimation_status": "Smart Crop Recommendation" if weather else "Smart Crop Recommendation — limited weather data",
            "weather": {
                "available": weather is not None,
                "temperature_c": temperature,
                "forecast_rainfall_mm": rainfall,
            },
            "recommendations": recommendations,
            "data_note": weather_note,
            "method_note": (
                "This is a transparent, configuration-based planning aid. It uses the saved farm location, "
                "available short-term weather, and calendar month; it is not a validated ML model or local agronomic prescription."
            ),
        }

    def _score_crop(
        self,
        crop: dict[str, Any],
        month: int,
        temperature: float | None,
        rainfall: float | None,
    ) -> dict[str, Any]:
        score = 40
        reasons: list[str] = []
        low, high = crop["temperature_range_c"]

        if temperature is None:
            reasons.append("Live temperature is unavailable; temperature suitability was not scored.")
        elif low <= temperature <= high:
            score += 30
            reasons.append(f"Current temperature ({temperature:.1f}°C) fits this planning range.")
        else:
            score += 8
            reasons.append(f"Current temperature ({temperature:.1f}°C) is outside this planning range.")

        if month in crop["suitable_months"]:
            score += 20
            reasons.append("The current calendar month is in this crop's configured planning window.")
        else:
            reasons.append("The current calendar month is outside this crop's configured planning window.")

        water_requirement = crop["water_requirement"].lower()
        if rainfall is None:
            reasons.append("Short-term rainfall is unavailable; water planning should be reviewed locally.")
        elif rainfall >= 12 and water_requirement == "high":
            score += 10
            reasons.append(f"The next-24-hour rainfall forecast ({rainfall:.1f} mm) supports higher water demand.")
        elif rainfall < 3 and water_requirement.startswith("low"):
            score += 10
            reasons.append(f"The next-24-hour rainfall forecast ({rainfall:.1f} mm) better fits lower water demand.")
        else:
            score += 5
            reasons.append(f"The next-24-hour rainfall forecast is {rainfall:.1f} mm; plan irrigation for this crop's water need.")

        score = min(max(score, 0), 100)
        status = "Suitable" if score >= 75 else "Consider" if score >= 55 else "Lower suitability"
        return {
            "crop_name": crop["name"],
            "suitability_score": score,
            "suitability_status": status,
            "reasons": reasons,
            "suitable_season": crop["suitable_season"],
            "water_requirement": crop["water_requirement"],
            "growing_duration": crop["growing_duration"],
        }

    @staticmethod
    def _number(value: Any) -> float | None:
        try:
            return float(value) if value is not None else None
        except (TypeError, ValueError):
            return None

    def _forecast_rainfall(self, weather: dict[str, Any] | None) -> float | None:
        if weather is None:
            return None
        values = (weather.get("hourly") or {}).get("rain") or []
        numeric = [self._number(value) for value in values[:24]]
        valid_values = [value for value in numeric if value is not None]
        return round(sum(valid_values), 1) if valid_values else None
