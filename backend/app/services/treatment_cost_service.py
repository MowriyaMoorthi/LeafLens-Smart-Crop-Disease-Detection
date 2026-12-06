"""Authenticated treatment-cost estimator using existing treatment advice."""

from __future__ import annotations

from collections.abc import Awaitable, Callable
from typing import Any

from app.repositories.diagnosis_history_repository import get_user_diagnosis_history
from app.repositories.farm_repository import FarmRepository
from app.services.treatment_cost_config import (
    DISEASE_CATEGORY_KEYWORDS,
    SEVERITY_QUANTITY_MULTIPLIERS,
    TREATMENT_COST_PROFILES,
)
from app.services.treatment_service import get_treatment_recommendation


class TreatmentCostService:
    def __init__(
        self,
        farm_repository: FarmRepository,
        history_loader: Callable[[str], Awaitable[list[dict[str, Any]]]] = get_user_diagnosis_history,
    ):
        self.farm_repository = farm_repository
        self._history_loader = history_loader

    async def get_estimate(self, user_id: str, farm_id: str, diagnosis_id: str | None = None) -> dict[str, Any]:
        farm = await self.farm_repository.find_for_user(user_id, farm_id)
        if farm is None:
            raise LookupError("Farm not found")
        area = self._positive_number(farm.get("area"))
        if area is None:
            raise ValueError("Farm area must be greater than zero for a treatment-cost estimate.")

        history = await self._history_loader(user_id)
        diagnosis = self._select_diagnosis(history, diagnosis_id)
        common = {
            "farm_id": str(farm.get("_id") or farm.get("id") or ""),
            "farm_name": str(farm.get("name") or "Farm").strip() or "Farm",
            "crop_name": str(farm.get("crop_name") or "Crop").strip() or "Crop",
            "farm_area_acres": round(area, 2),
            "currency": "INR",
            "currency_symbol": "₹",
            "pricing_status": "Estimated planning prices — not live market prices",
            "disclaimer": (
                "Actual prices and quantities can vary by location, brand, supplier, season, crop label, "
                "and local regulations. Confirm product registration and label instructions before application."
            ),
        }
        if diagnosis is None:
            return {
                **common,
                "status": "no_diagnosis",
                "message": "No saved disease diagnosis is available. Analyze a leaf first, then save the diagnosis to estimate treatment cost.",
                "diagnosis": None,
                "treatment": None,
                "cost": None,
            }

        disease = str(diagnosis.get("disease") or "Unknown disease")
        severity = str(diagnosis.get("severity") or "Unknown")
        treatment = get_treatment_recommendation(disease)
        diagnosis_response = {
            "id": str(diagnosis.get("_id") or diagnosis.get("id") or ""),
            "disease": disease,
            "severity": severity,
            "confidence": self._number(diagnosis.get("confidence")),
            "created_at": diagnosis.get("created_at"),
        }
        if treatment.get("status") == "healthy":
            return {
                **common,
                "status": "no_treatment_needed",
                "message": "The selected diagnosis is healthy; no treatment-cost estimate is needed.",
                "diagnosis": diagnosis_response,
                "treatment": self._treatment_response(treatment),
                "cost": None,
            }

        profile = TREATMENT_COST_PROFILES[self._disease_category(disease)]
        multiplier = SEVERITY_QUANTITY_MULTIPLIERS.get(severity.casefold(), 1.0)
        quantity = area * profile["quantity_per_acre"] * multiplier
        product_cost = quantity * profile["estimated_unit_price_inr"]
        application_cost = area * profile["estimated_application_cost_per_acre_inr"] * multiplier
        total_cost = product_cost + application_cost
        return {
            **common,
            "status": "estimated",
            "message": "Treatment cost estimate generated from the selected diagnosis and farm area.",
            "diagnosis": diagnosis_response,
            "treatment": self._treatment_response(treatment),
            "cost": {
                "cost_item": profile["cost_item"],
                "estimated_quantity": round(quantity, 2),
                "quantity_unit": profile["quantity_unit"],
                "estimated_unit_cost_inr": round(profile["estimated_unit_price_inr"], 2),
                "severity_quantity_multiplier": multiplier,
                "estimated_product_cost_inr": round(product_cost, 2),
                "additional_estimated_cost_inr": round(application_cost, 2),
                "additional_cost_label": "Estimated application labour and protective supplies",
                "estimated_total_treatment_cost_inr": round(total_cost, 2),
                "breakdown": [
                    {"label": "Estimated treatment product", "amount_inr": round(product_cost, 2)},
                    {"label": "Estimated application labour and protective supplies", "amount_inr": round(application_cost, 2)},
                ],
            },
        }

    @staticmethod
    def _select_diagnosis(history: list[dict[str, Any]], diagnosis_id: str | None) -> dict[str, Any] | None:
        if not history:
            return None
        if diagnosis_id is None:
            return history[0]
        for diagnosis in history:
            if str(diagnosis.get("_id") or diagnosis.get("id")) == diagnosis_id:
                return diagnosis
        raise LookupError("Selected diagnosis not found")

    @staticmethod
    def _treatment_response(treatment: dict[str, Any]) -> dict[str, Any]:
        chemical = treatment.get("chemical_treatment") or []
        organic = treatment.get("organic_treatment") or []
        recommended = chemical[0] if chemical else organic[0] if organic else treatment.get("summary")
        return {"summary": treatment.get("summary") or "Treatment advice unavailable.", "recommended_treatment": recommended}

    @staticmethod
    def _disease_category(disease: str) -> str:
        normalized = disease.casefold().replace("_", " ")
        for category, keywords in DISEASE_CATEGORY_KEYWORDS.items():
            if any(keyword in normalized for keyword in keywords):
                return category
        return "general"

    @staticmethod
    def _number(value: Any) -> float | None:
        try:
            return float(value) if value is not None else None
        except (TypeError, ValueError):
            return None

    def _positive_number(self, value: Any) -> float | None:
        number = self._number(value)
        return number if number is not None and number > 0 else None
