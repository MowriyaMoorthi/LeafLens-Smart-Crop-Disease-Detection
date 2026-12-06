from fastapi import APIRouter, Header, HTTPException, Query

from app.services.weather_service import get_weather_with_risk
from app.utils.localization import normalize_language


router = APIRouter(
    tags=["Weather"],
)


@router.get("/current")
async def current_weather(
    latitude: float = Query(..., description="Location latitude"),
    longitude: float = Query(..., description="Location longitude"),
    lang: str | None = Query(default=None, description="Preferred language (en, ta, hi)"),
    accept_language: str | None = Header(default=None, alias="Accept-Language"),
):
    """
    Get current weather and weather-based crop disease risk.
    """
    effective_lang = normalize_language(lang or accept_language)

    try:
        result = await get_weather_with_risk(
            latitude=latitude,
            longitude=longitude,
            lang=effective_lang,
        )

        return {
            "message": "Weather data retrieved successfully",
            "data": result,
        }

    except Exception as e:
        raise HTTPException(
            status_code=502,
            detail=f"Unable to retrieve weather data: {str(e)}",
        )