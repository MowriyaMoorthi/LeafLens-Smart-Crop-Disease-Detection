"""Maintainable planning rules for the Smart Crop Recommendation baseline.

These settings are broad advisory ranges, not local agronomic prescriptions,
live agricultural statistics, or a validated ML dataset.  Review them with a
local agricultural extension expert before using them for farm decisions.
"""

CROP_RECOMMENDATION_CONFIG = (
    {
        "name": "Rice",
        "temperature_range_c": (20, 35),
        "suitable_months": (6, 7, 8, 9),
        "suitable_season": "Rainy-season planning window",
        "water_requirement": "High",
        "growing_duration": "About 100–150 days",
    },
    {
        "name": "Maize",
        "temperature_range_c": (18, 32),
        "suitable_months": (6, 7, 8, 9, 10),
        "suitable_season": "Warm/rainy planning window",
        "water_requirement": "Moderate",
        "growing_duration": "About 90–120 days",
    },
    {
        "name": "Tomato",
        "temperature_range_c": (18, 30),
        "suitable_months": (8, 9, 10, 11, 12, 1),
        "suitable_season": "Mild-season planning window",
        "water_requirement": "Moderate",
        "growing_duration": "About 90–120 days",
    },
    {
        "name": "Millet",
        "temperature_range_c": (20, 35),
        "suitable_months": (6, 7, 8, 9),
        "suitable_season": "Warm/rainy planning window",
        "water_requirement": "Low",
        "growing_duration": "About 75–110 days",
    },
    {
        "name": "Chickpea",
        "temperature_range_c": (15, 28),
        "suitable_months": (10, 11, 12, 1),
        "suitable_season": "Cool/dry planning window",
        "water_requirement": "Low to moderate",
        "growing_duration": "About 100–140 days",
    },
)
