from __future__ import annotations

from datetime import datetime, timedelta
from typing import Any

from app.repositories.farm_repository import FarmRepository
from app.services.weather_service import get_weather, resolve_location_coordinates
from app.utils.localization import (
    IRRIGATION_TRANSLATIONS,
    WEATHER_CODE_DESCRIPTIONS,
    normalize_language,
)


class IrrigationService:
    def __init__(self, repository: FarmRepository):
        self.repository = repository

    async def get_recommendation(
        self,
        user_id: str,
        farm_id: str,
        lang: str = "en",
    ) -> dict[str, Any]:
        farm = await self.repository.find_for_user(user_id, farm_id)
        if farm is None:
            raise LookupError("Farm not found")

        location = (farm.get("location") or farm.get("name") or "").strip()
        latitude, longitude = await self._resolve_coordinates(location)
        weather = await get_weather(latitude=latitude, longitude=longitude)
        recommendation = self._build_recommendation(farm, weather, lang=lang)
        return recommendation

    async def _resolve_coordinates(self, location: str) -> tuple[float, float]:
        return await resolve_location_coordinates(location)

    def _build_recommendation(
        self,
        farm: dict[str, Any],
        weather: dict[str, Any],
        lang: str = "en",
    ) -> dict[str, Any]:
        normalized_lang = normalize_language(lang)
        current = weather.get("current") or {}
        hourly = weather.get("hourly") or {}
        temperatures = hourly.get("temperature_2m") or []
        humidities = hourly.get("relative_humidity_2m") or []
        rain_values = hourly.get("rain") or []
        precipitation_probability = hourly.get("precipitation_probability") or []

        crop_name = (farm.get("crop_name") or "Crop").strip() or "Crop"
        farm_name = (farm.get("name") or "Farm").strip() or "Farm"
        current_temp = self._as_float(current.get("temperature"))
        current_humidity = self._as_float(current.get("humidity"))
        current_rain = self._as_float(current.get("rain"))
        condition_summary = self._describe_weather_code(
            current.get("weather_code"), lang=normalized_lang
        )

        next_24h_rain = self._sum_values(rain_values[:24])
        next_24h_probability = max((self._as_float(value) for value in precipitation_probability[:24]), default=0.0)
        avg_temp = self._average_values(temperatures[:24])
        avg_humidity = self._average_values(humidities[:24])
        crop_water_need = self._crop_water_requirement(crop_name)
        growth_stage = self._growth_stage(farm)

        if current_temp is not None and current_temp > 32:
            temp_risk = 18
        elif current_temp is not None and current_temp > 28:
            temp_risk = 10
        else:
            temp_risk = 0

        humidity_risk = 0
        if current_humidity is not None:
            if current_humidity < 40:
                humidity_risk = 18
            elif current_humidity < 55:
                humidity_risk = 10

        rain_risk = 0
        if next_24h_rain >= 10:
            rain_risk = -26
        elif next_24h_rain >= 5:
            rain_risk = -15
        elif next_24h_rain > 0:
            rain_risk = -8

        water_need_risk = 12 if crop_water_need == "high" else 6
        score = temp_risk + humidity_risk + water_need_risk + rain_risk

        if next_24h_rain >= 8 and next_24h_probability >= 60:
            base_status = "Rain Expected — Delay Irrigation"
            status_key = "delay"
            en_reason = (
                f"Forecast shows about {next_24h_rain:.1f} mm of rain over the next 24 hours, "
                "which should reduce irrigation demand for this crop."
            )
            ta_reason = f"அடுத்த 24 மணிநேரத்தில் சுமார் {next_24h_rain:.1f} மி.மீ மழை எதிர்பார்க்கப்படுவதால் இப்போது நீர்ப்பாசனம் தேவையில்லை."
            hi_reason = f"अगले 24 घंटों में लगभग {next_24h_rain:.1f} मिमी बारिश का अनुमान है, जिससे सिंचाई की मांग कम हो जाएगी।"
        elif crop_water_need == "high" and (
            current_temp is not None and current_temp >= 30
            or current_humidity is not None and current_humidity < 50
            or next_24h_rain < 4
        ):
            base_status = "High Water Requirement"
            status_key = "high"
            en_reason = (
                f"{crop_name} has a high water requirement and current conditions are warm or dry, "
                "so water demand remains elevated."
            )
            ta_reason = f"{crop_name} பயிருக்கு அதிக நீர் தேவைப்படுகிறது, தற்போதைய சூழல் வெப்பமாக இருப்பதால் தொடர்ந்து சீரான நீர்ப்பாசனம் தேவை."
            hi_reason = f"{crop_name} फसल को अधिक पानी की आवश्यकता होती है और वर्तमान मौसम शुष्क है, इसलिए नियमित सिंचाई आवश्यक है।"
        elif score >= 18 or (
            current_temp is not None
            and current_temp >= 30
            and current_humidity is not None
            and current_humidity < 55
            and next_24h_rain < 5
        ):
            base_status = "Irrigation Recommended"
            status_key = "recommended"
            en_reason = (
                f"Current weather is warm and relatively dry, with limited rainfall expected. "
                f"This crop is in the {growth_stage} stage and benefits from timely moisture support."
            )
            ta_reason = f"வானிலை வெப்பமாகவும் வறண்டதாகவும் உள்ளது, குறைந்த மழையே எதிர்பார்க்கப்படுகிறது. பயிர் வளர்ச்சிக்கு பாசனம் பயனுள்ளதாக இருக்கும்."
            hi_reason = f"मौसम गर्म और सूखा है और कम बारिश की संभावना है। फसल की अच्छी वृद्धि के लिए समय पर सिंचाई करें।"
        else:
            base_status = "Irrigation Not Required"
            status_key = "not_required"
            en_reason = (
                "Current weather and short-term forecast indicate adequate moisture or expected rainfall, "
                "so irrigation demand is low right now."
            )
            ta_reason = "தற்போதைய வானிலை மற்றும் முன்னறிவிப்பின்படி போதுமான ஈரப்பதம் உள்ளது, எனவே இன்று பாசனம் தேவையில்லை."
            hi_reason = "वर्तमान मौसम और पूर्वानुमान के अनुसार मिट्टी में पर्याप्त नमी है, इसलिए आज सिंचाई की जरूरत नहीं है।"

        next_recommended_time = self._next_recommended_time(base_status)

        # Localization mapping
        trans = IRRIGATION_TRANSLATIONS.get(
            normalized_lang, IRRIGATION_TRANSLATIONS["en"]
        )
        display_status = trans["status_map"].get(base_status, base_status)
        display_action = trans["actions"].get(status_key, "")
        if normalized_lang == "ta":
            display_reason = ta_reason
        elif normalized_lang == "hi":
            display_reason = hi_reason
        else:
            display_reason = en_reason

        return {
            "farm_id": str(farm.get("_id") or farm.get("id") or ""),
            "farm_name": farm_name,
            "crop_name": crop_name,
            "location": (farm.get("location") or "").strip() or farm_name,
            "status": display_status,
            "status_code": status_key,
            "recommended_action": display_action,
            "reason": display_reason,
            "next_recommended_time": next_recommended_time,
            "current_weather": condition_summary,
            "temperature": current_temp,
            "humidity": current_humidity,
            "rain_forecast_mm": round(next_24h_rain, 1),
            "rain_probability_percent": int(round(next_24h_probability)),
            "average_temperature": round(avg_temp, 1) if avg_temp is not None else None,
            "average_humidity": round(avg_humidity, 1) if avg_humidity is not None else None,
            "crop_water_requirement": crop_water_need,
            "growth_stage": growth_stage,
            "source_note": trans.get("source_note", "Weather/crop-based recommendation — soil sensor data unavailable."),
            "sensor_ready": False,
            "weather": {
                "temperature_c": current_temp,
                "humidity_percent": current_humidity,
                "rain_mm": current_rain,
                "forecast_rain_mm": round(next_24h_rain, 1),
                "forecast_probability_percent": int(round(next_24h_probability)),
            },
        }

    def _next_recommended_time(self, status: str) -> str:
        if status == "Rain Expected — Delay Irrigation":
            target = datetime.now() + timedelta(hours=12)
        elif status == "High Water Requirement":
            target = datetime.now() + timedelta(hours=6)
        elif status == "Irrigation Recommended":
            target = datetime.now() + timedelta(hours=4)
        else:
            target = datetime.now() + timedelta(days=1)

        return target.strftime("%a, %I:%M %p")

    def _crop_water_requirement(self, crop_name: str) -> str:
        lowered = crop_name.lower()
        high_demand = [
            "rice",
            "paddy",
            "sugarcane",
            "cotton",
            "banana",
            "watermelon",
        ]
        moderate_demand = [
            "maize",
            "corn",
            "wheat",
            "tomato",
            "potato",
            "pepper",
            "cabbage",
            "onion",
        ]
        if any(item in lowered for item in high_demand):
            return "high"
        if any(item in lowered for item in moderate_demand):
            return "moderate"
        return "moderate"

    def _growth_stage(self, farm: dict[str, Any]) -> str:
        planting_date = farm.get("planting_date")
        harvest_date = farm.get("expected_harvest_date")
        if planting_date is None or harvest_date is None:
            return "vegetative"

        try:
            planting = datetime.fromisoformat(str(planting_date))
            harvest = datetime.fromisoformat(str(harvest_date))
        except ValueError:
            return "vegetative"

        if harvest <= planting:
            return "vegetative"

        total_days = (harvest - planting).days
        elapsed_days = (datetime.now() - planting).days
        if total_days <= 0:
            return "vegetative"

        progress = elapsed_days / total_days
        if progress < 0.33:
            return "early growth"
        if progress < 0.7:
            return "vegetative"
        return "reproductive"

    def _describe_weather_code(self, code: Any, lang: str = "en") -> str:
        if code is None:
            if lang == "ta":
                return "வானிலை தரவு கிடைக்கவில்லை"
            if lang == "hi":
                return "मौसम डेटा अनुपलब्ध है"
            return "Current weather unavailable"

        code_int = int(code)
        if code_int in WEATHER_CODE_DESCRIPTIONS:
            trans = WEATHER_CODE_DESCRIPTIONS[code_int]
            return trans.get(lang, trans.get("en", "Variable weather"))

        if lang == "ta":
            return "மாறிவரும் வானிலை"
        if lang == "hi":
            return "परिवर्तनशील मौसम"
        return "Variable weather"

    def _as_float(self, value: Any) -> float | None:
        if value is None:
            return None
        if isinstance(value, (int, float)):
            return float(value)
        if isinstance(value, str):
            try:
                return float(value)
            except ValueError:
                return None
        return None

    def _sum_values(self, values: list[Any]) -> float:
        total = 0.0
        for value in values:
            current = self._as_float(value)
            if current is not None:
                total += current
        return total

    def _average_values(self, values: list[Any]) -> float | None:
        numeric = [value for value in (self._as_float(item) for item in values) if value is not None]
        if not numeric:
            return None
        return sum(numeric) / len(numeric)
