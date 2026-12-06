from typing import Any

from app.utils.localization import normalize_language, TREATMENT_TRANSLATIONS


ENGLISH_TREATMENTS: dict[str, dict[str, Any]] = {
    "healthy": {
        "status": "healthy",
        "summary": "No disease was detected.",
        "organic_treatment": [
            "Continue regular crop monitoring.",
            "Maintain good field sanitation.",
            "Provide adequate sunlight and airflow.",
        ],
        "chemical_treatment": [],
        "prevention": [
            "Use healthy planting material.",
            "Avoid unnecessary leaf wetness.",
            "Monitor the crop regularly for new symptoms.",
        ],
        "safety": [
            "Do not apply pesticides unless a pest or disease is confirmed.",
        ],
    },
    "early_blight": {
        "status": "diseased",
        "summary": (
            "Early blight is commonly managed using sanitation, "
            "good airflow, careful irrigation, and appropriate "
            "fungicide protection when required."
        ),
        "organic_treatment": [
            "Remove severely infected leaves.",
            "Remove infected plant debris from the field.",
            "Apply suitable organic disease-management products "
            "only according to their label.",
        ],
        "chemical_treatment": [
            "Use a fungicide registered for early blight on the "
            "specific crop.",
            "Rotate fungicide groups to reduce resistance risk.",
            "Follow the product label for dose, spray interval, "
            "crop suitability, and pre-harvest interval.",
        ],
        "prevention": [
            "Avoid overhead irrigation where possible.",
            "Keep foliage dry.",
            "Improve spacing and airflow.",
            "Remove weeds and infected lower leaves.",
            "Use disease-free planting material.",
        ],
        "safety": [
            "Wear the protective equipment specified on the pesticide label.",
            "Never exceed the label dose.",
            "Observe the stated pre-harvest interval.",
        ],
    },
    "late_blight": {
        "status": "diseased",
        "summary": (
            "Late blight can spread rapidly under favorable wet "
            "conditions and requires early disease management."
        ),
        "organic_treatment": [
            "Remove and safely dispose of severely infected plant material.",
            "Improve airflow around plants.",
            "Avoid prolonged leaf wetness.",
        ],
        "chemical_treatment": [
            "Use a fungicide specifically registered for late blight "
            "on the affected crop.",
            "Follow the product label for application timing and interval.",
            "Rotate fungicide groups to reduce resistance risk.",
        ],
        "prevention": [
            "Scout plants regularly.",
            "Avoid unnecessary overhead irrigation.",
            "Remove infected plant material promptly.",
            "Use healthy planting material.",
        ],
        "safety": [
            "Follow the pesticide label and local agricultural regulations.",
            "Observe the required pre-harvest interval.",
        ],
    },
    "powdery_mildew": {
        "status": "diseased",
        "summary": "Powdery mildew is a fungal disease that commonly appears as white powdery growth.",
        "organic_treatment": [
            "Remove heavily infected leaves.",
            "Improve air circulation.",
            "Use an appropriate organic fungicide only according to its label.",
        ],
        "chemical_treatment": [
            "Use a fungicide registered for powdery mildew on the specific crop.",
            "Rotate fungicide groups where applicable.",
            "Follow the product label for application instructions.",
        ],
        "prevention": [
            "Avoid overcrowding.",
            "Improve sunlight and airflow.",
            "Remove severely infected plant material.",
            "Monitor new growth regularly.",
        ],
        "safety": [
            "Follow all pesticide label instructions.",
            "Use recommended protective equipment.",
        ],
    },
    "bacterial_spot": {
        "status": "diseased",
        "summary": "Bacterial diseases are commonly managed through sanitation and prevention of spread.",
        "organic_treatment": [
            "Remove severely infected plant material.",
            "Sanitize tools after working with infected plants.",
            "Avoid working with wet foliage.",
        ],
        "chemical_treatment": [
            "Use only a bactericide registered for the specific crop and disease.",
            "Follow the product label for application timing and rate.",
        ],
        "prevention": [
            "Use disease-free seeds or planting material.",
            "Avoid overhead irrigation.",
            "Improve field sanitation.",
            "Avoid handling plants when foliage is wet.",
        ],
        "safety": [
            "Use pesticides only according to their approved label.",
        ],
    },
    "mosaic_virus": {
        "status": "diseased",
        "summary": (
            "Viral diseases generally cannot be cured after infection, "
            "so prevention and removal of infected plants are important."
        ),
        "organic_treatment": [
            "Remove severely infected plants where appropriate.",
            "Control weeds that may host the virus or its vectors.",
        ],
        "chemical_treatment": [
            "There is generally no chemical treatment that cures "
            "an already infected plant.",
            "Control insect vectors only when necessary and using "
            "locally registered products.",
        ],
        "prevention": [
            "Use certified disease-free planting material.",
            "Control important insect vectors.",
            "Sanitize tools.",
            "Remove infected plants promptly.",
        ],
        "safety": [
            "Use pesticides only when required and according to the label.",
        ],
    },
    "generic_fungal": {
        "status": "diseased",
        "summary": (
            "Disease management should combine sanitation, "
            "good airflow, moisture management, and appropriate "
            "crop-specific disease control."
        ),
        "organic_treatment": [
            "Remove severely infected leaves and plant debris.",
            "Improve airflow around plants.",
            "Avoid prolonged leaf wetness.",
            "Use an approved organic disease-control product "
            "only according to its label.",
        ],
        "chemical_treatment": [
            "Use a fungicide registered for the identified disease "
            "and crop.",
            "Rotate fungicide groups where appropriate.",
            "Follow the product label for rate, interval, crop, "
            "and pre-harvest requirements.",
        ],
        "prevention": [
            "Use healthy planting material.",
            "Maintain good field sanitation.",
            "Avoid excessive irrigation.",
            "Monitor the crop regularly.",
        ],
        "safety": [
            "Follow the pesticide label exactly.",
            "Use appropriate protective equipment.",
            "Observe the required pre-harvest interval.",
        ],
    },
    "unknown": {
        "status": "diseased",
        "summary": (
            "A disease was detected, but a specific treatment profile "
            "is not yet available."
        ),
        "organic_treatment": [
            "Remove severely infected plant material.",
            "Maintain good field sanitation.",
            "Avoid unnecessary leaf wetness.",
        ],
        "chemical_treatment": [
            "Consult a local agricultural expert before applying chemicals.",
            "Use only products registered for the specific crop and disease.",
        ],
        "prevention": [
            "Monitor the crop regularly.",
            "Use healthy planting material.",
            "Maintain good airflow and sanitation.",
        ],
        "safety": [
            "Do not apply an unidentified pesticide without checking its label.",
        ],
    },
}


def _resolve_category(disease: str) -> str:
    if "healthy" in disease:
        return "healthy"
    if "early blight" in disease:
        return "early_blight"
    if "late blight" in disease:
        return "late_blight"
    if "powdery mildew" in disease:
        return "powdery_mildew"
    if any(
        k in disease
        for k in ("bacterial spot", "bacterial speck", "bacterial blight")
    ):
        return "bacterial_spot"
    if "mosaic" in disease:
        return "mosaic_virus"
    if any(
        keyword in disease
        for keyword in [
            "rust",
            "scab",
            "leaf mold",
            "septoria",
            "target spot",
            "black rot",
            "anthracnose",
            "gray mold",
        ]
    ):
        return "generic_fungal"
    return "unknown"


def get_treatment_recommendation(
    disease_name: str,
    lang: str = "en",
) -> dict[str, Any]:
    """
    Return treatment and prevention recommendations
    based on the AI-detected disease, localized for en, ta, hi.
    """
    normalized_lang = normalize_language(lang)
    disease = disease_name.lower().replace("_", " ")
    category = _resolve_category(disease)

    english_profile = ENGLISH_TREATMENTS.get(
        category, ENGLISH_TREATMENTS["unknown"]
    )

    if normalized_lang == "en":
        return dict(english_profile)

    # Localized lookup
    lang_dict = TREATMENT_TRANSLATIONS.get(normalized_lang, {})
    localized_profile = lang_dict.get(category)

    if not localized_profile:
        return dict(english_profile)

    return {
        "status": english_profile["status"],
        "summary": localized_profile.get("summary", english_profile["summary"]),
        "organic_treatment": localized_profile.get(
            "organic_treatment", english_profile["organic_treatment"]
        ),
        "chemical_treatment": localized_profile.get(
            "chemical_treatment", english_profile["chemical_treatment"]
        ),
        "prevention": localized_profile.get(
            "prevention", english_profile["prevention"]
        ),
        "safety": localized_profile.get("safety", english_profile["safety"]),
    }