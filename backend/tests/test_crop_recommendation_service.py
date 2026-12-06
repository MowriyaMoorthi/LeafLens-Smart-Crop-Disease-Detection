import asyncio

import pytest

from app.services.crop_recommendation_service import CropRecommendationService


class FakeFarmRepository:
    def __init__(self, farm):
        self.farm = farm

    async def find_for_user(self, user_id, farm_id):
        return self.farm if farm_id == "farm-1" else None


async def fake_coordinates(location):
    return 12.0, 77.0


async def fair_weather(latitude, longitude):
    return {"current": {"temperature": 25.0}, "hourly": {"rain": [1.0] * 24}}


def test_ranks_configuration_based_recommendations_with_live_weather():
    async def run_test():
        service = CropRecommendationService(
            FakeFarmRepository({"_id": "farm-1", "name": "North field", "location": "Bengaluru"}),
            fair_weather,
            fake_coordinates,
        )
        result = await service.get_recommendations("user-1", "farm-1")
        assert result["recommendation_type"] == "smart_crop_recommendation_rule_based"
        assert result["weather"]["available"] is True
        assert len(result["recommendations"]) >= 3
        assert result["recommendations"] == sorted(
            result["recommendations"], key=lambda crop: crop["suitability_score"], reverse=True
        )

    asyncio.run(run_test())


def test_weather_failure_returns_limited_data_recommendations():
    async def unavailable_weather(latitude, longitude):
        raise RuntimeError("Weather offline")

    async def run_test():
        service = CropRecommendationService(
            FakeFarmRepository({"_id": "farm-1", "location": "Chennai"}),
            unavailable_weather,
            fake_coordinates,
        )
        result = await service.get_recommendations("user-1", "farm-1")
        assert result["weather"]["available"] is False
        assert "limited weather data" in result["estimation_status"].lower()
        assert result["recommendations"]

    asyncio.run(run_test())


def test_missing_location_is_reported_without_weather_lookup():
    async def run_test():
        service = CropRecommendationService(FakeFarmRepository({"_id": "farm-1", "location": " "}))
        with pytest.raises(ValueError, match="saved farm location"):
            await service.get_recommendations("user-1", "farm-1")

    asyncio.run(run_test())
