from fastapi import APIRouter, Header, HTTPException
from pydantic import BaseModel, Field

from app.services.nutrient_service import analyze_nutrient_symptoms
from app.utils.localization import normalize_language


router = APIRouter(tags=["Nutrient Advisory"])


class NutrientRequest(BaseModel):
    symptoms: list[str] = Field(
        ...,
        min_length=1,
        description="Visible plant symptoms selected by the user",
    )
    lang: str | None = Field(
        default=None,
        description="Preferred language for advice (en, ta, hi)",
    )


@router.post("/analyze")
async def analyze_nutrients(
    request: NutrientRequest,
    accept_language: str | None = Header(default=None, alias="Accept-Language"),
):
    effective_lang = normalize_language(request.lang or accept_language)

    try:
        result = analyze_nutrient_symptoms(
            request.symptoms,
            lang=effective_lang,
        )

        return {
            "message": "Nutrient analysis completed",
            "data": result,
        }

    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Nutrient analysis failed: {str(e)}",
        )