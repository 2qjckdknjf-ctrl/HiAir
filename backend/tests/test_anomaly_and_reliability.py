import json
from dataclasses import asdict

import pytest
from app.services.anomaly_detector import SourceReading, detect_anomalies, independently_verify
from app.services.provider_reliability import (
    ReliabilitySignal,
    ReliabilityStage,
    classify_provider_reading,
    open_incident,
)


def test_classify_missing_and_false_zero_signals() -> None:
    assert classify_provider_reading(aqi=None, raw_aqi_token="-", age_seconds=10) == ReliabilitySignal.MISSING_API_DATA
    assert (
        classify_provider_reading(aqi=0, raw_aqi_token="unknown", age_seconds=10) == ReliabilitySignal.FALSE_ZERO
    )
    assert classify_provider_reading(aqi=0, raw_aqi_token="0", age_seconds=10) is None
    assert (
        classify_provider_reading(aqi=12, raw_aqi_token="12", age_seconds=9000) == ReliabilitySignal.STALE_AQI
    )


def test_reliability_loop_alert_to_verify() -> None:
    incident = open_incident("openmeteo", ReliabilitySignal.STALE_AQI, "inc-1")
    assert incident.stage == ReliabilityStage.ALERT
    incident.advance("opened_ticket")
    incident.advance("checked_provider_status")
    incident.record_validation(passed=True, note="independent_obs_confirm_stale")
    incident.record_fix("refresh_cache_ttl_tuning")
    incident.record_post_fix_verification(passed=True, note="fresh_reading_ok")
    assert incident.stage == ReliabilityStage.CLOSED
    assert incident.post_fix_verified is True


def test_two_stage_anomaly_distinguishes_source_issues() -> None:
    history = [
        SourceReading("openmeteo", "bcn", f"2026-11-01T{hour:02d}:00:00+00:00", 40 + (hour % 3))
        for hour in range(10)
    ]
    spike = SourceReading("openmeteo", "bcn", "2026-11-01T10:00:00+00:00", 200)
    missing = SourceReading("openmeteo", "bcn", "2026-11-01T11:00:00+00:00", None, source_status="missing")
    candidates = detect_anomalies(history + [spike, missing], min_history=8, z_threshold=3.0)
    reasons = {c.reason for c in candidates}
    assert "source_missing" in reasons
    assert "aqi_zscore" in reasons

    spike_candidate = next(c for c in candidates if c.reason == "aqi_zscore")
    peers = [SourceReading("waqi", "bcn", "2026-11-01T10:00:00+00:00", 45)]
    verdict = independently_verify(spike_candidate, corroborating=peers)
    assert verdict.independently_verified is True

    missing_candidate = next(c for c in candidates if c.reason == "source_missing")
    missing_verdict = independently_verify(missing_candidate, corroborating=[])
    assert missing_verdict.verification_reason == "source_quality_issue_not_pollution"
    assert missing_verdict.false_positive is False


def _constant_aqi_history(aqi: int, *, count: int = 8) -> list[SourceReading]:
    return [
        SourceReading("openmeteo", "bcn", f"2026-11-01T{hour:02d}:00:00+00:00", aqi)
        for hour in range(count)
    ]


@pytest.mark.parametrize(("baseline", "current"), [(40, 200), (40, 0), (0, 200), (0, 1)])
def test_constant_baseline_deviation_is_a_candidate_without_fabricated_zscore(baseline, current):
    observation = SourceReading("openmeteo", "bcn", "2026-11-01T08:00:00+00:00", current)

    candidates = detect_anomalies(_constant_aqi_history(baseline) + [observation])

    assert len(candidates) == 1
    candidate = candidates[0]
    assert candidate.provider == observation.provider
    assert candidate.location_key == observation.location_key
    assert candidate.observed_at == observation.observed_at
    assert candidate.aqi == current
    assert candidate.reason == "aqi_constant_baseline_deviation"
    assert candidate.z_score is None
    # A zero-variance z-score is undefined, not a finite placeholder or Infinity.
    assert json.loads(json.dumps(asdict(candidate), allow_nan=False))["z_score"] is None


@pytest.mark.parametrize("baseline", [0, 40])
def test_constant_baseline_unchanged_reading_is_not_an_anomaly(baseline):
    assert detect_anomalies(_constant_aqi_history(baseline, count=9)) == []


def test_constant_baseline_still_requires_minimum_history():
    observation = SourceReading("openmeteo", "bcn", "2026-11-01T08:00:00+00:00", 200)
    assert detect_anomalies(_constant_aqi_history(40, count=7) + [observation]) == []


@pytest.mark.parametrize(("provider", "location"), [("waqi", "bcn"), ("openmeteo", "madrid")])
def test_constant_baseline_history_does_not_cross_provider_or_location(provider, location):
    observation = SourceReading(provider, location, "2026-11-01T08:00:00+00:00", 200)
    assert detect_anomalies(_constant_aqi_history(40) + [observation]) == []


@pytest.mark.parametrize(
    ("aqi", "source_status", "reason"),
    [
        (None, "ok", "aqi_missing"),
        (200, "missing", "source_missing"),
        (200, "stale", "source_stale"),
        (200, "outage", "source_outage"),
    ],
)
def test_constant_baseline_preserves_source_quality_classification(aqi, source_status, reason):
    observation = SourceReading("openmeteo", "bcn", "2026-11-01T08:00:00+00:00", aqi, source_status)
    candidates = detect_anomalies(_constant_aqi_history(40) + [observation])
    assert len(candidates) == 1
    assert candidates[0].reason == reason
    assert candidates[0].z_score is None


@pytest.mark.parametrize(
    ("aqi", "status", "reason"), [(40, "stale", "source_stale"), (None, "ok", "aqi_missing")]
)
def test_constant_baseline_does_not_count_unusable_history(aqi, status, reason):
    history = [
        SourceReading("openmeteo", "bcn", f"2026-11-01T{hour:02d}:00:00+00:00", aqi, status)
        for hour in range(8)
    ]
    observation = SourceReading("openmeteo", "bcn", "2026-11-01T08:00:00+00:00", 200)
    candidates = detect_anomalies(history + [observation])
    assert len(candidates) == 8
    assert all(candidate.reason == reason for candidate in candidates)


@pytest.mark.parametrize("history_hour", [8, 9])
def test_constant_baseline_does_not_count_same_time_or_future_observations(history_hour):
    history = _constant_aqi_history(40, count=7) + [
        SourceReading("openmeteo", "bcn", f"2026-11-01T{history_hour:02d}:00:00+00:00", 40)
    ]
    observation = SourceReading("openmeteo", "bcn", "2026-11-01T08:00:00+00:00", 200)
    assert detect_anomalies(history + [observation]) == []


@pytest.mark.parametrize(
    ("peer_aqi", "verified", "reason"),
    [
        (None, False, "no_independent_corroboration"),
        (45, True, "peer_providers_disagree"),
        (205, False, "peers_near_candidate_likely_false_positive"),
    ],
)
def test_constant_baseline_candidate_still_requires_independent_verification(peer_aqi, verified, reason):
    observation = SourceReading("openmeteo", "bcn", "2026-11-01T08:00:00+00:00", 200)
    candidates = detect_anomalies(_constant_aqi_history(40) + [observation])
    assert len(candidates) == 1
    peers = [] if peer_aqi is None else [SourceReading("waqi", "bcn", observation.observed_at, peer_aqi)]

    verdict = independently_verify(candidates[0], corroborating=peers)

    assert verdict.independently_verified is verified
    assert verdict.false_positive is (not verified)
    assert verdict.verification_reason == reason


def test_nonconstant_baseline_still_respects_zscore_threshold():
    history = [
        SourceReading("openmeteo", "bcn", f"2026-11-01T{hour:02d}:00:00+00:00", 40 + hour)
        for hour in range(8)
    ]
    observation = SourceReading("openmeteo", "bcn", "2026-11-01T08:00:00+00:00", 200)
    candidates = detect_anomalies(history + [observation])
    assert len(candidates) == 1
    assert candidates[0].reason == "aqi_zscore"
    assert candidates[0].z_score == 68.302
    assert detect_anomalies(history + [observation], z_threshold=100) == []
