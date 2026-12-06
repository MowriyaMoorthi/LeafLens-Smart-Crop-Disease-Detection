from typing import Any

from app.utils.localization import normalize_language, NUTRIENT_TRANSLATIONS


NUTRIENT_GUIDE = {
    "Nitrogen (N)": {
        "symptoms": [
            "Older leaves are turning yellow",
            "Overall plant growth appears slow",
            "Leaves look pale green",
        ],
        "multilingual_keywords": [
            "yellow", "pale", "slow", "மஞ்சள்", "வெளிறிய", "வளர்ச்சி குறைவு", "पीली", "हल्का हरा", "धीमी वृद्धि"
        ],
        "advice": (
            "Nitrogen deficiency may be associated with yellowing of older "
            "leaves and slow growth. Consider soil testing before applying "
            "nitrogen fertilizer."
        ),
        "sources": [
            "Nitrogen-rich organic manure",
            "Compost",
            "Recommended nitrogen fertilizer based on soil test",
        ],
    },
    "Phosphorus (P)": {
        "symptoms": [
            "Plant growth is stunted",
            "Older leaves may develop dark green or purplish coloration",
            "Root development appears weak",
        ],
        "multilingual_keywords": [
            "stunted", "purplish", "purple", "root", "ஊதா", "வேர்", "வளர்ச்சி குன்றியது", "बैंगनी", "जड़", "रुकी हुई वृद्धि"
        ],
        "advice": (
            "Phosphorus deficiency can affect root development and plant "
            "growth. Confirm through soil testing before fertilizer application."
        ),
        "sources": [
            "Well-decomposed organic manure",
            "Rock phosphate where appropriate",
            "Recommended phosphorus fertilizer based on soil test",
        ],
    },
    "Potassium (K)": {
        "symptoms": [
            "Older leaf edges are yellow or brown",
            "Leaf margins may appear scorched",
            "Plant may have weak stems",
        ],
        "multilingual_keywords": [
            "edges", "scorched", "margins", "brown", "ஓரங்கள்", "கருகிய", "பழுப்பு", "किनारे", "झुलसे", "भूरे"
        ],
        "advice": (
            "Potassium deficiency may cause yellowing or scorching along "
            "older leaf margins. Soil testing is recommended before treatment."
        ),
        "sources": [
            "Compost and organic matter",
            "Potassium fertilizer based on soil test",
            "Appropriate potassium-rich soil amendments",
        ],
    },
    "Iron (Fe)": {
        "symptoms": [
            "Young leaves become yellow",
            "Leaf veins may remain greener than the leaf tissue",
            "New growth appears pale",
        ],
        "multilingual_keywords": [
            "young", "veins", "இளம் இலைகள்", "நரம்புகள்", "नई पत्तियां", "नसें"
        ],
        "advice": (
            "Iron deficiency commonly affects younger leaves first. Soil "
            "pH and iron availability should be checked before treatment."
        ),
        "sources": [
            "Iron-containing soil amendments",
            "Foliar iron application when recommended",
            "Correcting unsuitable soil pH where appropriate",
        ],
    },
    "Magnesium (Mg)": {
        "symptoms": [
            "Older leaves show yellowing between veins",
            "Leaf veins may remain green",
            "Yellowing begins on older foliage",
        ],
        "multilingual_keywords": [
            "between veins", "interveinal", "நரம்புகளுக்கு இடையே", "नसों के बीच"
        ],
        "advice": (
            "Magnesium deficiency may appear as interveinal yellowing on "
            "older leaves. Soil testing can help confirm the deficiency."
        ),
        "sources": [
            "Magnesium-containing soil amendments",
            "Dolomitic lime where soil conditions require it",
            "Recommended magnesium fertilizer",
        ],
    },
}

MESSAGES = {
    "en": {
        "insufficient_data": "Please select at least one visible plant symptom.",
        "no_match": "The selected symptoms do not strongly match the current nutrient advisory knowledge base.",
        "success": "Nutrient deficiency advisory generated from the selected symptoms.",
        "disclaimer": (
            "This is a symptom-based advisory, not a laboratory "
            "diagnosis. Confirm nutrient deficiency with appropriate "
            "soil or plant testing before applying fertilizer."
        ),
    },
    "ta": {
        "insufficient_data": "தயவுசெய்து குறைந்தது ஒரு இலை அறிகுறியையாவது தேர்ந்தெடுக்கவும்.",
        "no_match": "தேர்ந்தெடுக்கப்பட்ட அறிகுறிகள் ஊட்டச்சத்து குறைபாடுகளுடன் வலுவாகப் பொருந்தவில்லை.",
        "success": "தேர்ந்தெடுக்கப்பட்ட அறிகுறிகளின் அடிப்படையில் ஊட்டச்சத்து ஆலோசனை உருவாக்கப்பட்டது.",
        "disclaimer": (
            "இது அறிகுறிகளை அடிப்படையாகக் கொண்ட ஆலோசனை மட்டுமே. "
            "உரமிடுவதற்கு முன் மண் பரிசோதனை மேற்கொள்வது நல்லது."
        ),
    },
    "hi": {
        "insufficient_data": "कृपया कम से कम एक लक्षण चुनें।",
        "no_match": "चुने गए लक्षण वर्तमान पोषक तत्व ज्ञानकोष से पूरी तरह मेल नहीं खाते।",
        "success": "चुने गए लक्षणों के आधार पर पोषक तत्व परामर्श तैयार किया गया।",
        "disclaimer": (
            "यह लक्षणों पर आधारित सलाह है। उर्वरक डालने से पहले "
            "उचित मिट्टी या पत्ती परीक्षण अवश्य कराएं।"
        ),
    },
}


def analyze_nutrient_symptoms(
    selected_symptoms: list[str],
    lang: str = "en",
) -> dict[str, Any]:
    """
    Provides a rule-based nutrient deficiency advisory, localized for en, ta, hi.
    """
    normalized_lang = normalize_language(lang)
    msg = MESSAGES.get(normalized_lang, MESSAGES["en"])

    if not selected_symptoms:
        return {
            "status": "insufficient_data",
            "message": msg["insufficient_data"],
            "recommendations": [],
        }

    normalized_symptoms = [
        symptom.strip().lower()
        for symptom in selected_symptoms
        if symptom.strip()
    ]

    results = []

    for nutrient, details in NUTRIENT_GUIDE.items():
        matching_symptoms = []

        for symptom in details["symptoms"]:
            s_lower = symptom.lower()
            if any(s_lower in user_s or user_s in s_lower for user_s in normalized_symptoms):
                matching_symptoms.append(symptom)

        # Also check multilingual keywords
        if not matching_symptoms:
            for kw in details.get("multilingual_keywords", []):
                kw_lower = kw.lower()
                if any(kw_lower in user_s for user_s in normalized_symptoms):
                    matching_symptoms.append(details["symptoms"][0])
                    break

        if matching_symptoms:
            match_count = len(matching_symptoms)
            total_symptoms = len(details["symptoms"])

            match_percentage = round(
                (match_count / total_symptoms) * 100,
                2,
            )

            # Localized advice and sources
            lang_dict = NUTRIENT_TRANSLATIONS.get(normalized_lang, {})
            nutrient_trans = lang_dict.get(nutrient)

            if nutrient_trans:
                advice = nutrient_trans.get("advice", details["advice"])
                sources = nutrient_trans.get("sources", details["sources"])
            else:
                advice = details["advice"]
                sources = details["sources"]

            results.append(
                {
                    "nutrient": nutrient,
                    "match_score": match_percentage,
                    "matching_symptoms": matching_symptoms,
                    "advice": advice,
                    "possible_sources": sources,
                }
            )

    results.sort(
        key=lambda item: item["match_score"],
        reverse=True,
    )

    if not results:
        return {
            "status": "no_match",
            "message": msg["no_match"],
            "recommendations": [],
        }

    return {
        "status": "success",
        "message": msg["success"],
        "disclaimer": msg["disclaimer"],
        "recommendations": results,
    }