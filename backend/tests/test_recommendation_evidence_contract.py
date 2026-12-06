"""P1 forecast confidence / recommendation evidence gaps (Dec 5 plan).

Reuses activity_plan_engine + forecast.quality. Does not change Risk Engine
thresholds. Completeness must not be mistaken for calibrated accuracy.
"""

from __future__ import annotations

from app.models.activity_plan import ActivityIntensity, ActivityType
from app.models.air import EnvironmentalInput, ProfileType, UserProfileContext
from app.models.forecast import EnvironmentalForecast, EnvironmentalForecastPoint, ForecastFreshness, ForecastQuality
from app.services import activity_plan_engine
from app.services.forecast.quality import classify_forecast, summarize_forecast


def _profile() -> UserProfileContext:
    return UserProfileContext(
        profile_id="profile-evidence",
        user_id="user-evidence",
        profile_type=ProfileType.ADULT_DEFAULT,
        home_lat=41.39,
        home_lon=2.17,
        timezone="Europe/Madrid",
    )


def _env(ts: str, *, aqi: int | None = 35, source: str = "openmeteo") -> EnvironmentalInput:
    return EnvironmentalInput(
        lat=41.39,
        lon=2.17,
        temperature=21.0,
        feels_like=21.0,
        humidity=50.0,
        aqi=aqi,
        pm25=8.0 if aqi is not None else None,
        pm10=12.0 if aqi is not None else None,
        ozone=35.0 if aqi is not None else None,
        uv=2.0,
        wind_speed=2.0,
        source=source,
        timestamp=ts,
        timezone="Europe/Madrid",
    )


def test_identical_as_issued_inputs_yield_stable_recommendation() -> None:
    hours = [
        _env("2026-12-05T07:00:00+01:00"),
        _env("2026-12-05T08:00:00+01:00"),
    ]
    kwargs = dict(
        profile=_profile(),
        environment=hours[0],
        hourly_points=hours,
        activity=ActivityType.WALKING,
        duration_minutes=60,
        intensity=ActivityIntensity.MODERATE,
        freshness="live",
        data_quality="complete",
        sources=["openmeteo"],
        generated_at="2026-12-05T06:00:00+01:00",
    )
    first = activity_plan_engine.build_activity_plan(**kwargs)
    second = activity_plan_engine.build_activity_plan(**kwargs)
    assert first.recommendedStart == second.recommendedStart
    assert first.recommendedWindow == second.recommendedWindow
    assert first.freshness == "live"
    assert first.dataQuality == "complete"
    assert first.sources == ["openmeteo"]


def test_stale_freshness_is_preserved_on_plan_not_relabeled_live() -> None:
    hours = [_env("2026-12-05T07:00:00+01:00"), _env("2026-12-05T08:00:00+01:00")]
    plan = activity_plan_engine.build_activity_plan(
        profile=_profile(),
        environment=hours[0],
        hourly_points=hours,
        activity=ActivityType.WALKING,
        freshness="stale",
        data_quality="partial",
        sources=["openmeteo"],
        missing_metrics=["aqi"],
    )
    assert plan.freshness == "stale"
    assert plan.dataQuality == "partial"
    assert "aqi" in plan.missingMetrics


def test_missing_aqi_does_not_become_zero_or_fabricated_complete() -> None:
    hours = [
        _env("2026-12-05T07:00:00+01:00", aqi=None),
        _env("2026-12-05T08:00:00+01:00", aqi=None),
    ]
    plan = activity_plan_engine.build_activity_plan(
        profile=_profile(),
        environment=hours[0],
        hourly_points=hours,
        activity=ActivityType.RUNNING,
        duration_minutes=45,
        intensity=ActivityIntensity.HIGH,
        data_quality="partial",
        missing_metrics=["aqi", "pm25_ugm3"],
    )
    assert plan.dataQuality != "complete" or plan.missingMetrics
    for hour in plan.hourly:
        assert "air_data_unavailable" in hour.reasonCodes or hour.score <= 40


def test_forecast_summary_separates_quality_from_freshness() -> None:
    point = EnvironmentalForecastPoint(
        timestamp="2026-12-05T07:00:00+01:00",
        timezone="Europe/Madrid",
        lat=41.39,
        lon=2.17,
        temperature_c=20.0,
        relative_humidity_pct=40.0,
        aqi=None,
        pm25_ugm3=None,
        missing_metrics=["aqi", "pm25_ugm3"],
    )
    quality, missing = classify_forecast([point])
    assert quality == ForecastQuality.PARTIAL
    assert "aqi" in missing
    forecast = EnvironmentalForecast(
        lat=41.39,
        lon=2.17,
        timezone="Europe/Madrid",
        generated_at="2026-12-05T06:00:00+01:00",
        fetched_at="2026-12-05T06:00:00+01:00",
        quality=quality,
        freshness=ForecastFreshness.STALE,
        sources=["openmeteo"],
        missing_metrics=missing,
        hourly=[point],
    )
    summary = summarize_forecast(forecast)
    assert summary.startswith("partial:stale:")
    # Completeness/freshness label is not a calibrated accuracy percentage.
    assert "%" not in summary


def test_shared_upstream_label_is_not_two_independent_sources() -> None:
    """Document contract: repeating CAMS-derived labels ≠ independent agreement."""
    hours = [
        _env("2026-12-05T07:00:00+01:00", source="cams"),
        _env("2026-12-05T08:00:00+01:00", source="cams"),
    ]
    plan = activity_plan_engine.build_activity_plan(
        profile=_profile(),
        environment=hours[0],
        hourly_points=hours,
        activity=ActivityType.WALKING,
        sources=["cams", "cams"],
    )
    # Engine may list sources as provided; agreement scoring must not treat duplicates
    # as independent. This test freezes the honest listing contract.
    assert plan.sources == ["cams", "cams"]
    assert len(set(plan.sources)) == 1
