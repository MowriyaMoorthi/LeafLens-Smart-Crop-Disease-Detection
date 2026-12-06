import pytest

from app.utils.localization import normalize_language
from app.services.treatment_service import get_treatment_recommendation
from app.services.disease_service import get_disease_details
from app.services.weather_service import calculate_disease_risk
from app.services.nutrient_service import analyze_nutrient_symptoms
from app.utils.localization import validate_requested_language


def test_normalize_language():
    assert normalize_language("en") == "en"
    assert normalize_language("ta") == "ta"
    assert normalize_language("hi") == "hi"
    assert normalize_language("te") == "te"
    assert normalize_language("ta-IN") == "ta"
    assert normalize_language("hi-IN") == "hi"
    assert normalize_language("te-IN") == "te"
    assert normalize_language("en-US") == "en"
    assert normalize_language("fr") == "en"
    assert normalize_language("") == "en"
    assert normalize_language(None) == "en"


def test_validate_requested_language():
    assert validate_requested_language(None) is None
    assert validate_requested_language("ta-IN") == "ta"
    assert validate_requested_language("hi_IN") == "hi"
    assert validate_requested_language("te_IN") == "te"

    with pytest.raises(ValueError, match="Language must be one of"):
        validate_requested_language("fr")


def test_treatment_recommendation_localization():
    en = get_treatment_recommendation("early blight", lang="en")
    assert en["status"] == "diseased"
    assert "Early blight is commonly managed" in en["summary"]
    assert len(en["organic_treatment"]) > 0

    ta = get_treatment_recommendation("early blight", lang="ta")
    assert ta["status"] == "diseased"
    assert "முன் பருவ கருகல்" in ta["summary"]
    assert len(ta["organic_treatment"]) > 0
    assert any("இலைகளை" in item for item in ta["organic_treatment"])

    hi = get_treatment_recommendation("early blight", lang="hi")
    assert hi["status"] == "diseased"
    assert "अगेती झुलसा" in hi["summary"]
    assert len(hi["organic_treatment"]) > 0

    te = get_treatment_recommendation("early blight", lang="te")
    assert te["status"] == "diseased"
    assert "మొదటి దశ పచ్చిక లేదా బ్లైట్" in te["summary"] or "మొదటి దశ బ్లైట్" in te["summary"]
    assert len(te["organic_treatment"]) > 0

    # Healthy crop
    ta_healthy = get_treatment_recommendation("healthy", lang="ta")
    assert ta_healthy["status"] == "healthy"
    assert "ஆரோக்கியமாக" in ta_healthy["summary"]

    # Unsupported language fallback
    fallback = get_treatment_recommendation("early blight", lang="unknown_lang")
    assert fallback["summary"] == en["summary"]


def test_disease_details_localization():
    en = get_disease_details("early blight", lang="en")
    assert en["available"] is True
    assert any("Alternaria solani" in c for c in en["causes"])

    ta = get_disease_details("early blight", lang="ta")
    assert ta["available"] is True
    # Preserves scientific pathogen name
    assert any("Alternaria solani" in c for c in ta["causes"])
    assert "தக்காளி" in ta["affected_crops"]

    hi = get_disease_details("early blight", lang="hi")
    assert hi["available"] is True
    assert any("Alternaria solani" in c for c in hi["causes"])
    assert "आलू" in hi["affected_crops"]

    te = get_disease_details("early blight", lang="te")
    assert te["available"] is True
    assert any("Alternaria solani" in c for c in te["causes"])
    assert "టొమాటో" in te["affected_crops"] or "బంగాళాదుంప" in te["affected_crops"]


def test_weather_risk_localization():
    en_risk = calculate_disease_risk(25.0, 90.0, 5.0, lang="en")
    assert en_risk["risk_level"] == "High"
    assert en_risk["risk_level_code"] == "high"
    assert "air circulation" in en_risk["advice"]

    ta_risk = calculate_disease_risk(25.0, 90.0, 5.0, lang="ta")
    assert ta_risk["risk_level"] == "அதிக ஆபத்து"
    assert ta_risk["risk_level_code"] == "high"
    assert "காற்றோட்டத்தை" in ta_risk["advice"]

    hi_risk = calculate_disease_risk(25.0, 90.0, 5.0, lang="hi")
    assert hi_risk["risk_level"] == "उच्च जोखिम"
    assert hi_risk["risk_level_code"] == "high"
    assert "वायु संचार" in hi_risk["advice"]

    te_risk = calculate_disease_risk(25.0, 90.0, 5.0, lang="te")
    assert te_risk["risk_level"] == "అధిక ప్రమాదం"
    assert te_risk["risk_level_code"] == "high"
    assert "గాలి ప్రసరణ" in te_risk["advice"]


def test_nutrient_service_localization():
    symptoms = ["Older leaves are turning yellow"]

    en_res = analyze_nutrient_symptoms(symptoms, lang="en")
    assert en_res["status"] == "success"
    assert "Nitrogen (N)" in en_res["recommendations"][0]["nutrient"]
    assert "Nitrogen deficiency" in en_res["recommendations"][0]["advice"]

    ta_res = analyze_nutrient_symptoms(symptoms, lang="ta")
    assert ta_res["status"] == "success"
    assert "தழைச்சத்து" in ta_res["recommendations"][0]["advice"]

    hi_res = analyze_nutrient_symptoms(symptoms, lang="hi")
    assert hi_res["status"] == "success"
    assert "नाइट्रोजन" in hi_res["recommendations"][0]["advice"]

    te_res = analyze_nutrient_symptoms(symptoms, lang="te")
    assert te_res["status"] == "success"
    assert "నైట్రోజన్" in te_res["recommendations"][0]["advice"] or "నత్రజని" in te_res["recommendations"][0]["advice"]
