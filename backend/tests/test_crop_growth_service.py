from datetime import date

from app.services.crop_growth_service import build_growth_summary


def test_growth_progress_and_stage_are_calculated_from_farm_dates():
    summary = build_growth_summary(
        {
            "_id": "farm-1",
            "name": "North Field",
            "crop_name": "Rice",
            "crop_variety": "Basmati",
            "planting_date": "2026-01-01",
            "expected_harvest_date": "2026-04-11",
        },
        today=date(2026, 2, 15),
    )
    assert summary["days_since_planting"] == 45
    assert summary["total_duration_days"] == 100
    assert summary["estimated_days_remaining"] == 55
    assert summary["growth_progress_percent"] == 45.0
    assert summary["current_growth_stage"] == "Vegetative"
    assert any(item["state"] == "current" for item in summary["timeline"])


def test_future_planting_and_missing_harvest_date_are_handled():
    summary = build_growth_summary(
        {
            "planting_date": "2026-10-15",
            "expected_harvest_date": None,
            "crop_name": "Unknown crop",
        },
        today=date(2026, 10, 8),
    )
    assert summary["days_since_planting"] == 0
    assert summary["growth_progress_percent"] == 0.0
    assert summary["current_growth_stage"] == "Not planted yet"
    assert summary["total_duration_days"] is None
    assert summary["estimated_days_remaining"] is None


def test_missing_planting_date_and_reversed_dates_do_not_create_negative_progress():
    missing = build_growth_summary(
        {
            "planting_date": None,
            "expected_harvest_date": "2026-10-20",
        },
        today=date(2026, 10, 8),
    )
    assert missing["growth_progress_percent"] is None
    assert missing["current_growth_stage"] is None
    assert missing["estimated_days_remaining"] == 12

    reversed_dates = build_growth_summary(
        {
            "planting_date": "2026-10-10",
            "expected_harvest_date": "2026-10-09",
        },
        today=date(2026, 10, 8),
    )
    assert reversed_dates["growth_progress_percent"] is None
    assert reversed_dates["total_duration_days"] is None
    assert reversed_dates["current_growth_stage"] is None
