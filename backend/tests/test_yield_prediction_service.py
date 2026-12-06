from datetime import date, timedelta
import asyncio

import pytest

from app.services.yield_prediction_service import YieldPredictionService


class FakeFarmRepository:
    def __init__(self, farm):
        self.farm = farm

    async def find_for_user(self, user_id, farm_id):
        return self.farm if farm_id == "farm-1" else None


async def fake_coordinates(location):
    return 12.0, 77.0


async def fair_weather(latitude, longitude):
    return {
        "current": {"temperature": 24.0},
        "hourly": {"rain": [1.0, 2.0]},
    }


def test_uses_real_farm_inputs_and_live_weather():
    asyncio.run(_test_uses_real_farm_inputs_and_live_weather())


async def _test_uses_real_farm_inputs_and_live_weather():
    today = date.today()
    farm = {
        "_id": "farm-1",
        "name": "North field",
        "location": "Bengaluru",
        "crop_name": "Tomato",
        "area": 2.5,
        "planting_date": (today - timedelta(days=45)).isoformat(),
        "expected_harvest_date": (today + timedelta(days=45)).isoformat(),
    }
    service = YieldPredictionService(
        FakeFarmRepository(farm), fair_weather, fake_coordinates
    )

    result = await service.get_prediction("user-1", "farm-1")

    assert result["farm_name"] == "North field"
    assert result["farm_area_acres"] == 2.5
    assert result["estimated_yield"] > 0
    assert result["weather"]["available"] is True
    assert result["prediction_type"] == "baseline_rule_based"
    assert any(factor["name"] == "Rainfall" for factor in result["factors"])


def test_missing_weather_returns_limited_baseline_without_fake_weather():
    asyncio.run(_test_missing_weather_returns_limited_baseline_without_fake_weather())


async def _test_missing_weather_returns_limited_baseline_without_fake_weather():
    async def unavailable_weather(latitude, longitude):
        raise RuntimeError("Weather offline")

    farm = {
        "_id": "farm-1",
        "name": "South field",
        "location": "Chennai",
        "crop_name": "Rice",
        "area": 1.0,
        "planting_date": None,
        "expected_harvest_date": None,
    }
    service = YieldPredictionService(
        FakeFarmRepository(farm), unavailable_weather, fake_coordinates
    )

    result = await service.get_prediction("user-1", "farm-1")

    assert result["estimated_yield"] >= 0
    assert result["weather"]["available"] is False
    assert result["estimation_status"] == "Baseline prediction with limited data"


def test_missing_farm_is_not_exposed():
    asyncio.run(_test_missing_farm_is_not_exposed())


async def _test_missing_farm_is_not_exposed():
    service = YieldPredictionService(FakeFarmRepository(None), fair_weather, fake_coordinates)

    with pytest.raises(LookupError, match="Farm not found"):
        await service.get_prediction("user-1", "missing")
