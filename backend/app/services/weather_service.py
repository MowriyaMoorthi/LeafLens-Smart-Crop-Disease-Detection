import httpx

from app.utils.localization import normalize_language, WEATHER_RISK_TRANSLATIONS


OPEN_METEO_URL = "https://api.open-meteo.com/v1/forecast"
GEOCODING_URL = "https://geocoding-api.open-meteo.com/v1/search"


async def resolve_location_coordinates(location: str) -> tuple[float, float]:
    """Resolve a saved farm location for services that need live weather."""
    normalized_location = location.strip()
    if not normalized_location:
        raise ValueError("Farm location is required for weather-based analysis.")

    async with httpx.AsyncClient(timeout=15.0) as client:
        response = await client.get(
            GEOCODING_URL,
            params={
                "name": normalized_location,
                "count": 1,
                "language": "en",
                "format": "json",
            },
        )
        response.raise_for_status()

    results = response.json().get("results") or []
    if not results:
        raise ValueError("Unable to find the saved farm location for weather analysis.")

    first = results[0]
    return float(first["latitude"]), float(first["longitude"])


async def get_weather(latitude: float, longitude: float) -> dict:
    """
    Fetch current weather and short-term forecast from Open-Meteo.
    """

    params = {
        "latitude": latitude,
        "longitude": longitude,
        "current": (
            "temperature_2m,"
            "relative_humidity_2m,"
            "precipitation,"
            "rain,"
            "weather_code"
        ),
        "hourly": (
            "temperature_2m,"
            "relative_humidity_2m,"
            "precipitation_probability,"
            "rain"
        ),
        "forecast_days": 2,
        "timezone": "auto",
    }

    async with httpx.AsyncClient(timeout=15.0) as client:
        response = await client.get(
            OPEN_METEO_URL,
            params=params,
        )

        response.raise_for_status()

        data = response.json()

    current = data.get("current", {})

    return {
        "latitude": latitude,
        "longitude": longitude,
        "timezone": data.get("timezone"),
        "current": {
            "temperature": current.get("temperature_2m"),
            "humidity": current.get("relative_humidity_2m"),
            "precipitation": current.get("precipitation"),
            "rain": current.get("rain"),
            "weather_code": current.get("weather_code"),
        },
        "hourly": data.get("hourly", {}),
    }


def calculate_disease_risk(
    temperature: float | None,
    humidity: float | None,
    rain: float | None,
    lang: str = "en",
) -> dict:
    """
    Estimate crop disease risk using weather conditions.
    Supports English ('en'), Tamil ('ta'), and Hindi ('hi').
    """

    normalized_lang = normalize_language(lang)
    trans = WEATHER_RISK_TRANSLATIONS.get(
        normalized_lang, WEATHER_RISK_TRANSLATIONS["en"]
    )

    score = 0
    reasons = []

    if temperature is not None:
        if 18 <= temperature <= 30:
            score += 25
            reasons.append(trans["reasons"]["temp_favorable"])
        elif 15 <= temperature <= 34:
            score += 10

    if humidity is not None:
        if humidity >= 85:
            score += 40
            reasons.append(trans["reasons"]["humidity_high"])
        elif humidity >= 70:
            score += 25
            reasons.append(trans["reasons"]["humidity_moderate"])

    if rain is not None:
        if rain > 0:
            score += 35
            reasons.append(trans["reasons"]["rain_recent"])

    score = min(score, 100)

    if score >= 70:
        base_level = "High"
    elif score >= 40:
        base_level = "Moderate"
    else:
        base_level = "Low"

    risk_level = trans["risk_levels"].get(base_level, base_level)
    advice = trans["advice"].get(base_level, "")

    return {
        "risk_score": score,
        "risk_level": risk_level,
        "risk_level_code": base_level.lower(),
        "reasons": reasons,
        "advice": advice,
    }


async def get_weather_with_risk(
    latitude: float,
    longitude: float,
    lang: str = "en",
) -> dict:
    """
    Fetch weather and calculate disease-risk information with localization.
    """

    weather = await get_weather(
        latitude=latitude,
        longitude=longitude,
    )

    current = weather["current"]

    risk = calculate_disease_risk(
        temperature=current.get("temperature"),
        humidity=current.get("humidity"),
        rain=current.get("rain"),
        lang=lang,
    )

    return {
        **weather,
        "disease_risk": risk,
    }
