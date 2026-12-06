import asyncio

import pytest

from app.services.treatment_cost_service import TreatmentCostService


class FakeFarmRepository:
    def __init__(self, farm):
        self.farm = farm

    async def find_for_user(self, user_id, farm_id):
        return self.farm if farm_id == "farm-1" else None


async def history_loader(user_id):
    return [
        {
            "_id": "diagnosis-1",
            "disease": "Early Blight",
            "severity": "Severe",
            "confidence": 94.0,
        },
        {
            "_id": "diagnosis-2",
            "disease": "Healthy",
            "severity": "Healthy",
            "confidence": 99.0,
        },
    ]


def test_latest_diagnosis_uses_treatment_and_area_severity_cost_rules():
    async def run_test():
        service = TreatmentCostService(
            FakeFarmRepository({"_id": "farm-1", "name": "North field", "crop_name": "Tomato", "area": 2.0}),
            history_loader,
        )
        result = await service.get_estimate("user-1", "farm-1")
        assert result["status"] == "estimated"
        assert result["diagnosis"]["disease"] == "Early Blight"
        assert result["treatment"]["recommended_treatment"]
        assert result["cost"]["estimated_quantity"] > 0
        assert result["cost"]["estimated_total_treatment_cost_inr"] > result["cost"]["estimated_product_cost_inr"]
        assert "not live market prices" in result["pricing_status"]

    asyncio.run(run_test())


def test_selected_healthy_diagnosis_has_no_treatment_cost():
    async def run_test():
        service = TreatmentCostService(
            FakeFarmRepository({"_id": "farm-1", "area": 1.0}),
            history_loader,
        )
        result = await service.get_estimate("user-1", "farm-1", "diagnosis-2")
        assert result["status"] == "no_treatment_needed"
        assert result["cost"] is None

    asyncio.run(run_test())


def test_missing_diagnosis_returns_empty_state_payload():
    async def no_history(user_id):
        return []

    async def run_test():
        service = TreatmentCostService(
            FakeFarmRepository({"_id": "farm-1", "area": 1.0}),
            no_history,
        )
        result = await service.get_estimate("user-1", "farm-1")
        assert result["status"] == "no_diagnosis"
        assert result["cost"] is None

    asyncio.run(run_test())


def test_invalid_area_is_rejected():
    async def run_test():
        service = TreatmentCostService(
            FakeFarmRepository({"_id": "farm-1", "area": 0}),
            history_loader,
        )
        with pytest.raises(ValueError, match="Farm area"):
            await service.get_estimate("user-1", "farm-1")

    asyncio.run(run_test())
