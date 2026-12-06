"""Editable planning assumptions for treatment-cost estimates.

Prices and application quantities are estimated planning values, not live
market prices, product-label instructions, or financial guarantees.
"""

SEVERITY_QUANTITY_MULTIPLIERS = {
    "mild": 0.75,
    "moderate": 1.0,
    "severe": 1.5,
}

TREATMENT_COST_PROFILES = {
    "fungal": {
        "cost_item": "Registered crop-appropriate fungicide planning estimate",
        "quantity_per_acre": 0.25,
        "quantity_unit": "L",
        "estimated_unit_price_inr": 650.0,
        "estimated_application_cost_per_acre_inr": 180.0,
    },
    "bacterial": {
        "cost_item": "Registered crop-appropriate bactericide planning estimate",
        "quantity_per_acre": 0.30,
        "quantity_unit": "L",
        "estimated_unit_price_inr": 700.0,
        "estimated_application_cost_per_acre_inr": 180.0,
    },
    "viral": {
        "cost_item": "Vector-management and sanitation planning estimate",
        "quantity_per_acre": 0.15,
        "quantity_unit": "L",
        "estimated_unit_price_inr": 600.0,
        "estimated_application_cost_per_acre_inr": 220.0,
    },
    "general": {
        "cost_item": "General disease-management planning estimate",
        "quantity_per_acre": 0.20,
        "quantity_unit": "L",
        "estimated_unit_price_inr": 625.0,
        "estimated_application_cost_per_acre_inr": 180.0,
    },
}

DISEASE_CATEGORY_KEYWORDS = {
    "bacterial": ("bacterial spot", "bacterial speck", "bacterial blight"),
    "viral": ("mosaic virus", "mosaic"),
    "fungal": (
        "blight", "powdery mildew", "rust", "scab", "leaf mold", "septoria",
        "target spot", "black rot", "anthracnose", "gray mold",
    ),
}
