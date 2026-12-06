def calculate_severity(disease: str, confidence: float) -> dict:
    """
    Calculate estimated disease severity and crop health score.

    Note:
    This MVP version estimates severity using AI confidence.
    It does not directly measure the infected leaf area.
    """

    normalized_disease = disease.lower().replace("_", " ")

    # Healthy leaf
    if "healthy" in normalized_disease:
        return {
            "severity": "Healthy",
            "health_score": 100,
            "description": (
                "The AI model identified the leaf as healthy."
            ),
        }

    # Diseased leaf
    if confidence >= 90:
        severity = "Severe"
        health_score = 35
        description = (
            "High-confidence disease prediction. "
            "Early treatment and close monitoring are recommended."
        )

    elif confidence >= 75:
        severity = "Moderate"
        health_score = 60
        description = (
            "Moderate estimated disease condition. "
            "Treatment and regular monitoring are recommended."
        )

    else:
        severity = "Mild"
        health_score = 80
        description = (
            "Lower-confidence disease prediction. "
            "Confirm the condition and monitor the crop closely."
        )

    return {
        "severity": severity,
        "health_score": health_score,
        "description": description,
    }