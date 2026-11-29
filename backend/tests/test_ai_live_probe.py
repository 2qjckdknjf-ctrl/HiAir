"""Exercise the release probe through real provenance, scoring and LLM policy."""

from __future__ import annotations

import importlib.util
import json
import sys
from contextlib import contextmanager
from datetime import UTC, datetime, timedelta
from pathlib import Path
from types import SimpleNamespace

import httpx
import pytest
from app.models.air import ProfileType, UserProfileContext
from app.models.risk import EnvironmentSnapshot
from app.services import (
    ai_explanation_service,
    ai_observability_repository,
    air_environment_service,
)

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "seed_ai_live_probe.py"
SPEC = importlib.util.spec_from_file_location("seed_ai_live_probe_under_test", SCRIPT)
assert SPEC is not None and SPEC.loader is not None
probe = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(probe)

SAFE_TEXT = "Выбирайте комфортную нагрузку и делайте перерывы."


@pytest.fixture
def harness(monkeypatch):
    profile = UserProfileContext(
        profile_id="private-profile-id",
        user_id="private-user-id",
        profile_type=ProfileType.ADULT_DEFAULT,
        home_lat=41.39,
        home_lon=2.17,
    )
    state = SimpleNamespace(
        profile=profile,
        requests=[],
        events=[],
        environment_requests=[],
        content=SAFE_TEXT,
        provider_error=None,
        event_receipt="test-fresh-event-id",
        event_write_error=None,
        snapshot=EnvironmentSnapshot(
            temperature_c=20,
            humidity_percent=40,
            feels_like=20,
            aqi=0,
            pm25=0,
            ozone=0,
            source="live",
            received_at=datetime.now(UTC).isoformat(),
            data_quality="complete",
        ),
    )

    def resolve(lat, lon, **kwargs):
        state.environment_requests.append((lat, lon, kwargs))
        return state.snapshot

    def transport(request):
        state.requests.append(request)
        if state.provider_error is not None:
            raise state.provider_error
        return httpx.Response(
            200, json={"choices": [{"message": {"content": state.content}}]}
        )

    def save_event(**kwargs):
        state.events.append(kwargs)
        if state.event_write_error is not None:
            raise state.event_write_error
        return state.event_receipt

    real_client = httpx.Client
    monkeypatch.setattr(
        ai_explanation_service.httpx,
        "Client",
        lambda **kwargs: real_client(transport=httpx.MockTransport(transport), **kwargs),
    )
    monkeypatch.setattr(
        ai_explanation_service,
        "settings",
        SimpleNamespace(
            openai_api_key="test-only-key",
            openai_model="test-model",
            openai_base_url="https://api.openai.com/v1/chat/completions",
            openai_prompt_version="test-probe-v1",
            openai_rate_limit_per_minute=0,
            openai_http_timeout_seconds=1.0,
            openai_max_tokens=120,
        ),
    )
    monkeypatch.setattr(ai_explanation_service, "ensure_prompt_version", lambda **kw: None)
    monkeypatch.setattr(ai_explanation_service, "save_explanation_event", save_event)
    monkeypatch.setattr(
        air_environment_service, "resolve_environment_snapshot", resolve
    )
    monkeypatch.setattr(
        air_environment_service, "settings", SimpleNamespace(environment_cache_ttl_seconds=900)
    )
    monkeypatch.setattr(probe.air_repository, "get_profile_context", lambda _: profile)
    monkeypatch.setattr(sys, "argv", [str(SCRIPT), "--profile-id", profile.profile_id])
    return state


@pytest.mark.parametrize("source", ["live", "cached"])
@pytest.mark.parametrize(
    ("metrics", "expected_risk"),
    [
        ({}, "low"),
        ({"temperature_c": 40, "feels_like": 46, "aqi": 180, "pm25": 90, "ozone": 180}, "very_high"),
    ],
)
def test_probe_uses_verified_environment_and_real_risk(harness, capsys, source, metrics, expected_risk):
    harness.snapshot = harness.snapshot.model_copy(update={"source": source, **metrics})

    assert probe.main() == 0

    assert harness.environment_requests == [
        (41.39, 2.17, {"prefer_live": True, "force_refresh": True})
    ]
    assert len(harness.requests) == 1
    request = harness.requests[0]
    assert str(request.url) == "https://api.openai.com/v1/chat/completions"
    body = json.loads(request.content)
    facts = json.loads(body["messages"][1]["content"].split("Structured input:\n", 1)[1])
    assert facts["overall_risk"] == expected_risk
    assert facts["recommendation_headline"] != "Moderate conditions"
    assert facts["recommendation_actions"] != ["Short walks are acceptable."]
    assert len(harness.events) == 1
    assert harness.events[-1]["used_fallback"] is False
    output = capsys.readouterr().out
    assert f"freshness={source}" in output
    assert "data_quality=complete" in output
    assert "verdict=PASS" in output
    assert harness.profile.profile_id not in output
    assert harness.profile.user_id not in output
    assert SAFE_TEXT not in output


@pytest.mark.parametrize("receipt", [None, "", " ", "write_error"])
def test_probe_requires_fresh_event_receipt_after_llm_success(harness, capsys, receipt):
    harness.event_receipt = receipt
    if receipt == "write_error":
        harness.event_write_error = RuntimeError("private persistence details")

    assert probe.main() == 1

    assert len(harness.requests) == 1
    assert len(harness.events) == 1  # Do not add a second, artificial fallback event.
    assert harness.events[0]["used_fallback"] is False
    output = capsys.readouterr().out
    assert "verdict=FAIL" in output
    assert "verdict=PASS" not in output
    assert "private persistence details" not in output


@pytest.mark.parametrize("write_error", [False, True])
def test_default_app_caller_keeps_best_effort_event_persistence(harness, write_error):
    harness.event_receipt = None
    if write_error:
        harness.event_write_error = RuntimeError("test persistence failure")
    environment = air_environment_service.load_environment(harness.profile)
    risk = probe.air_risk_engine.evaluate_risk(harness.profile, environment)
    recommendation = probe.air_recommendation_engine.generate_recommendation(harness.profile, risk)

    text, source = ai_explanation_service.generate_explanation(
        profile=harness.profile,
        risk=risk,
        recommendation=recommendation,
        data_quality=environment.data_quality,
        freshness=environment.freshness,
    )

    assert (text, source) == (SAFE_TEXT, "llm")
    assert len(harness.requests) == 1
    assert len(harness.events) == 1


@pytest.mark.parametrize("commit_fails", [False, True])
def test_probe_waits_for_real_repository_commit(harness, monkeypatch, commit_fails):
    writes = []
    committed = []

    @contextmanager
    def cursor():
        yield SimpleNamespace(execute=lambda query, values: writes.append((query, values)))

    @contextmanager
    def connection():
        yield SimpleNamespace(cursor=cursor)
        if commit_fails:
            raise RuntimeError("test commit failure")
        committed.append(True)

    monkeypatch.setattr(ai_observability_repository, "get_connection", connection)
    monkeypatch.setattr(
        ai_explanation_service,
        "save_explanation_event",
        ai_observability_repository.save_explanation_event,
    )

    assert probe.main() == (1 if commit_fails else 0)

    assert len(harness.requests) == 1
    assert len(writes) == 1
    assert "INSERT INTO ai_explanation_events" in writes[0][0]
    assert committed == ([] if commit_fails else [True])


@pytest.mark.parametrize(
    "overrides",
    [
        {"source": "sample"},
        {"source": "mock"},
        {"source": "unknown"},
        {"ozone": None},
        {"aqi": None, "pm25": None, "ozone": None},
        {"data_quality": "partial"},
        {"data_quality": "unknown"},
        {"received_at": None},
        {"received_at": "malformed"},
        {"received_at": "2000-01-01T00:00:00+00:00"},
        {"received_at": (datetime.now(UTC) + timedelta(days=1)).isoformat()},
    ],
)
def test_probe_rejects_unverified_or_incomplete_environment_before_llm(harness, capsys, overrides):
    harness.snapshot = harness.snapshot.model_copy(update=overrides)

    assert probe.main() == 1

    assert len(harness.environment_requests) == 1
    assert harness.requests == []
    assert harness.events == []
    assert "verdict=FAIL" in capsys.readouterr().out


@pytest.mark.parametrize("failure", ["timeout", "unsafe", "empty"])
def test_probe_fails_when_real_llm_path_falls_back(harness, capsys, failure):
    if failure == "timeout":
        harness.provider_error = httpx.ReadTimeout("test provider timeout")
    else:
        harness.content = "medical diagnosis" if failure == "unsafe" else ""

    assert probe.main() == 1

    assert len(harness.requests) == 1
    assert harness.events[-1]["used_fallback"] is True
    output = capsys.readouterr().out
    assert "explanationSource=template_fallback" in output
    assert "verdict=FAIL" in output
    assert harness.profile.profile_id not in output


def test_probe_reports_environment_failure_as_failure_not_no_profiles(harness, monkeypatch, capsys):
    def unavailable(*args, **kwargs):
        raise RuntimeError("private provider details")

    monkeypatch.setattr(air_environment_service, "resolve_environment_snapshot", unavailable)

    assert probe.main() == 1
    assert harness.requests == []
    output = capsys.readouterr().out
    assert "verdict=FAIL" in output
    assert "private provider details" not in output


@pytest.mark.parametrize(("row", "failure", "expected"), [(None, False, 3), (None, True, 1)])
def test_only_empty_profile_table_gets_no_profiles_exit(harness, monkeypatch, capsys, row, failure, expected):
    @contextmanager
    def cursor():
        if failure:
            raise RuntimeError("private database details")
        yield SimpleNamespace(execute=lambda _: None, fetchone=lambda: row)

    @contextmanager
    def connection():
        yield SimpleNamespace(cursor=cursor)

    monkeypatch.setattr(probe, "get_connection", connection)
    monkeypatch.setattr(sys, "argv", [str(SCRIPT)])

    assert probe.main() == expected
    assert harness.requests == []
    output = capsys.readouterr().out
    assert ("reason=no_profiles" in output) is (expected == 3)
    assert "private database details" not in output


def test_missing_explicit_profile_is_failure(harness, monkeypatch, capsys):
    monkeypatch.setattr(probe.air_repository, "get_profile_context", lambda _: None)

    assert probe.main() == 1
    assert harness.requests == []
    output = capsys.readouterr().out
    assert "verdict=FAIL" in output
    assert harness.profile.profile_id not in output
