from typing import Any


def calculate_crop_health_analytics(
    history: list[dict[str, Any]],
) -> dict[str, Any]:
    """
    Calculate crop health analytics from diagnosis history.

    This feature uses existing diagnosis records.
    No new AI model is used here.
    """

    if not history:
        return {
            "status": "no_data",
            "message": "No diagnosis history available for analytics.",
            "summary": {
                "total_diagnoses": 0,
                "average_confidence": 0,
                "average_health_score": 0,
            },
            "disease_frequency": [],
            "severity_distribution": [],
            "health_score_trend": [],
            "recent_diagnoses": [],
        }

    total_diagnoses = len(history)

    confidence_values = [
        float(item.get("confidence", 0))
        for item in history
    ]

    health_score_values = [
        float(item.get("health_score", 0))
        for item in history
    ]

    average_confidence = round(
        sum(confidence_values) / total_diagnoses,
        2,
    )

    average_health_score = round(
        sum(health_score_values) / total_diagnoses,
        2,
    )

    # -----------------------------
    # Disease Frequency
    # -----------------------------

    disease_counts: dict[str, int] = {}

    for item in history:
        disease = str(
            item.get("disease", "Unknown")
        )

        disease_counts[disease] = (
            disease_counts.get(disease, 0) + 1
        )

    disease_frequency = [
        {
            "disease": disease,
            "count": count,
        }
        for disease, count in disease_counts.items()
    ]

    disease_frequency.sort(
        key=lambda item: item["count"],
        reverse=True,
    )

    # -----------------------------
    # Severity Distribution
    # -----------------------------

    severity_counts: dict[str, int] = {}

    for item in history:
        severity = str(
            item.get("severity", "Unknown")
        )

        severity_counts[severity] = (
            severity_counts.get(severity, 0) + 1
        )

    severity_distribution = [
        {
            "severity": severity,
            "count": count,
        }
        for severity, count in severity_counts.items()
    ]

    # -----------------------------
    # Health Score Trend
    # -----------------------------

    health_score_trend = []

    for item in reversed(history):
        health_score_trend.append(
            {
                "date": item.get("created_at"),
                "health_score": item.get(
                    "health_score",
                    0,
                ),
                "disease": item.get(
                    "disease",
                    "Unknown",
                ),
            }
        )

    # -----------------------------
    # Recent Diagnoses
    # -----------------------------

    recent_diagnoses = []

    for item in history[:5]:
        recent_diagnoses.append(
            {
                "disease": item.get(
                    "disease",
                    "Unknown",
                ),
                "confidence": item.get(
                    "confidence",
                    0,
                ),
                "severity": item.get(
                    "severity",
                    "Unknown",
                ),
                "health_score": item.get(
                    "health_score",
                    0,
                ),
                "created_at": item.get(
                    "created_at",
                ),
            }
        )

    return {
        "status": "success",
        "message": "Crop health analytics generated successfully.",
        "summary": {
            "total_diagnoses": total_diagnoses,
            "average_confidence": average_confidence,
            "average_health_score": average_health_score,
        },
        "disease_frequency": disease_frequency,
        "severity_distribution": severity_distribution,
        "health_score_trend": health_score_trend,
        "recent_diagnoses": recent_diagnoses,
    }