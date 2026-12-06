from typing import Any

from app.utils.localization import normalize_language, DISEASE_DETAILS_TRANSLATIONS


DISEASE_DETAILS: dict[str, dict[str, Any]] = {
    "early blight": {
        "symptoms": [
            "Dark brown spots may appear on older leaves.",
            "Spots can develop concentric ring patterns.",
            "Affected leaves may turn yellow and fall early.",
        ],
        "causes": [
            "Caused by the fungus Alternaria solani.",
            "Disease can increase with warm and humid conditions.",
            "Infected plant debris can help the disease survive.",
        ],
        "affected_crops": [
            "Potato",
            "Tomato",
        ],
    },

    "late blight": {
        "symptoms": [
            "Dark water-soaked spots may appear on leaves.",
            "Brown or black lesions can spread rapidly.",
            "Severely infected foliage may collapse.",
        ],
        "causes": [
            "Caused by a plant-pathogenic oomycete.",
            "Cool and wet conditions can favor disease development.",
            "Infected plant material can spread the disease.",
        ],
        "affected_crops": [
            "Potato",
            "Tomato",
        ],
    },

    "powdery mildew": {
        "symptoms": [
            "White powder-like growth appears on leaves.",
            "Leaves may become yellow or distorted.",
            "Severe infection can reduce plant growth.",
        ],
        "causes": [
            "Caused by powdery mildew fungi.",
            "Poor airflow can increase disease pressure.",
            "The disease can spread between plants.",
        ],
        "affected_crops": [
            "Various crops",
        ],
    },

    "mosaic virus": {
        "symptoms": [
            "Leaves may show light and dark green mosaic patterns.",
            "Leaves can become distorted or curled.",
            "Plant growth may become reduced.",
        ],
        "causes": [
            "Caused by plant viruses.",
            "Some viruses can spread through insect vectors.",
            "Infected planting material can spread the disease.",
        ],
        "affected_crops": [
            "Various crops",
        ],
    },

    "bacterial spot": {
        "symptoms": [
            "Small dark spots may develop on leaves.",
            "Spots can enlarge under favorable conditions.",
            "Severely affected leaves may yellow and drop.",
        ],
        "causes": [
            "Caused by bacterial pathogens.",
            "Wet foliage can favor bacterial spread.",
            "Infected seeds or plant material may introduce the disease.",
        ],
        "affected_crops": [
            "Tomato",
            "Pepper",
        ],
    },

    "apple scab": {
        "symptoms": [
            "Olive or dark spots can appear on leaves.",
            "Leaves may become distorted or drop early.",
            "Fruit can develop scabby lesions.",
        ],
        "causes": [
            "Caused by the fungus Venturia inaequalis.",
            "Wet spring conditions can favor infection.",
            "Infected fallen leaves can provide a source of spores.",
        ],
        "affected_crops": [
            "Apple",
        ],
    },
}


def _find_disease_key(disease_name: str) -> str | None:
    normalized = (
        disease_name
        .lower()
        .replace("_", " ")
        .replace("___", " ")
    )

    for disease_key in DISEASE_DETAILS:
        if disease_key in normalized:
            return disease_key

    return None


def get_disease_details(
    disease_name: str,
    lang: str = "en",
) -> dict[str, Any]:
    """
    Return symptoms, causes, and affected crops for a disease,
    localized for en, ta, hi with safe fallback.
    """
    disease_key = _find_disease_key(disease_name)

    if disease_key is None:
        return {
            "available": False,
            "symptoms": [],
            "causes": [],
            "affected_crops": [],
        }

    english_profile = DISEASE_DETAILS[disease_key]
    normalized_lang = normalize_language(lang)

    if normalized_lang == "en":
        return {
            "available": True,
            **english_profile,
        }

    # Localized lookup
    lang_dict = DISEASE_DETAILS_TRANSLATIONS.get(normalized_lang, {})
    localized_profile = lang_dict.get(disease_key)

    if not localized_profile:
        return {
            "available": True,
            **english_profile,
        }

    return {
        "available": True,
        "symptoms": localized_profile.get("symptoms", english_profile["symptoms"]),
        "causes": localized_profile.get("causes", english_profile["causes"]),
        "affected_crops": localized_profile.get(
            "affected_crops", english_profile["affected_crops"]
        ),
    }