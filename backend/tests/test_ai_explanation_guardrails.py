from types import SimpleNamespace

import httpx
import pytest
from app.models.air import (
    ProfileType,
    RecommendationCard,
    RiskAssessmentResult,
    RiskLevel,
    UserProfileContext,
)
from app.services import ai_explanation_service
from app.services.localization import localized_risk_level


def _llm_settings(**overrides: object) -> SimpleNamespace:
    values = {
        "openai_api_key": "test-key",
        "openai_model": "gpt-4o-mini",
        "openai_base_url": "https://api.openai.com/v1/chat/completions",
        "openai_prompt_version": "hiair-expl-v1",
        "openai_rate_limit_per_minute": 60,
        "openai_http_timeout_seconds": 8.0,
        "openai_max_tokens": 120,
    }
    values.update(overrides)
    return SimpleNamespace(**values)


def build_profile() -> UserProfileContext:
    return UserProfileContext(
        profile_id="profile-1",
        user_id="user-1",
        profile_type=ProfileType.ADULT_DEFAULT,
        age_group="adult",
        heat_sensitivity_level=2,
        respiratory_sensitivity_level=2,
        activity_level="moderate",
        timezone="UTC",
        home_lat=41.39,
        home_lon=2.17,
    )


def build_risk() -> RiskAssessmentResult:
    return RiskAssessmentResult(
        overallRisk=RiskLevel.HIGH,
        heatRisk=RiskLevel.HIGH,
        airRisk=RiskLevel.MODERATE,
        outdoorRisk=RiskLevel.HIGH,
        indoorVentilationRisk=RiskLevel.MODERATE,
        safeWindows=[],
        recommendationFlags=["avoid_outdoor_now"],
        reasonCodes=["high_heat"],
    )


def test_fallback_when_api_key_missing(monkeypatch) -> None:
    monkeypatch.setattr(
        ai_explanation_service,
        "settings",
        _llm_settings(openai_api_key=""),
    )
    monkeypatch.setattr(ai_explanation_service, "ensure_prompt_version", lambda **kwargs: None)
    monkeypatch.setattr(ai_explanation_service, "save_explanation_event", lambda **kwargs: "event-1")
    text, source = ai_explanation_service.generate_explanation(
        build_profile(),
        build_risk(),
        RecommendationCard(headline="h", summary="s", actions=["a"]),
        risk_assessment_id="assessment-1",
        data_quality="complete",
        freshness="live",
    )
    assert source == "template_fallback"
    assert "уровень риска" in text
    assert "высокий" in text
    assert "high" not in text  # raw enum token must not leak into RU copy


def test_localized_risk_level_labels() -> None:
    assert localized_risk_level("ru", "low") == "низкий"
    assert localized_risk_level("en", "low") == "low"
    assert localized_risk_level("es", "very_high") == "muy alto"
    assert localized_risk_level("fr", "moderate") == "modéré"


def test_guardrail_blocks_unsafe_text(monkeypatch) -> None:
    class FakeResponse:
        def raise_for_status(self) -> None:
            return None

        def json(self) -> dict:
            return {"choices": [{"message": {"content": "Это диагноз и вам срочно нужно лечение"}}]}

    class FakeClient:
        def __init__(self, timeout: float) -> None:
            self.timeout = timeout

        def __enter__(self):
            return self

        def __exit__(self, exc_type, exc, tb) -> None:
            return None

        def post(self, url: str, json: dict, headers: dict) -> FakeResponse:
            return FakeResponse()

    monkeypatch.setattr(
        ai_explanation_service,
        "settings",
        _llm_settings(),
    )
    monkeypatch.setattr(ai_explanation_service, "ensure_prompt_version", lambda **kwargs: None)
    monkeypatch.setattr(ai_explanation_service, "save_explanation_event", lambda **kwargs: "event-1")
    monkeypatch.setattr(ai_explanation_service.httpx, "Client", FakeClient)
    text, source = ai_explanation_service.generate_explanation(
        build_profile(),
        build_risk(),
        RecommendationCard(headline="h", summary="s", actions=["a"]),
        risk_assessment_id="assessment-1",
        data_quality="complete",
        freshness="live",
    )
    assert source == "template_fallback"
    assert "диагноз" not in text.lower()


def test_llm_success_when_api_returns_safe_text(monkeypatch) -> None:
    class FakeResponse:
        def raise_for_status(self) -> None:
            return None

        def json(self) -> dict:
            return {"choices": [{"message": {"content": "Сегодня лучше сократить активность на улице и проветрить позже."}}]}

    class FakeClient:
        def __init__(self, timeout: float) -> None:
            self.timeout = timeout

        def __enter__(self):
            return self

        def __exit__(self, exc_type, exc, tb) -> None:
            return None

        def post(self, url: str, json: dict, headers: dict) -> FakeResponse:
            return FakeResponse()

    monkeypatch.setattr(
        ai_explanation_service,
        "settings",
        _llm_settings(),
    )
    monkeypatch.setattr(ai_explanation_service, "ensure_prompt_version", lambda **kwargs: None)
    monkeypatch.setattr(ai_explanation_service, "save_explanation_event", lambda **kwargs: "event-1")
    monkeypatch.setattr(ai_explanation_service.httpx, "Client", FakeClient)
    text, source = ai_explanation_service.generate_explanation(
        build_profile(),
        build_risk(),
        RecommendationCard(headline="h", summary="s", actions=["a"]),
        risk_assessment_id="assessment-1",
        data_quality="complete",
        freshness="live",
    )
    assert source == "llm"
    assert "улице" in text


def test_rate_limit_falls_back(monkeypatch) -> None:
    monkeypatch.setattr(
        ai_explanation_service,
        "settings",
        _llm_settings(openai_rate_limit_per_minute=1),
    )
    monkeypatch.setattr(ai_explanation_service, "ensure_prompt_version", lambda **kwargs: None)
    monkeypatch.setattr(ai_explanation_service, "save_explanation_event", lambda **kwargs: "event-1")
    monkeypatch.setattr(ai_explanation_service, "_openai_rate_limit_allowed", lambda profile_id: False)
    text, source = ai_explanation_service.generate_explanation(
        build_profile(),
        build_risk(),
        RecommendationCard(headline="h", summary="s", actions=["a"]),
        risk_assessment_id="assessment-1",
        data_quality="complete",
        freshness="live",
    )
    assert source == "template_fallback"
    assert text


def test_allow_llm_false_skips_openai(monkeypatch) -> None:
    monkeypatch.setattr(
        ai_explanation_service,
        "settings",
        _llm_settings(),
    )

    def _boom(*args, **kwargs):
        raise AssertionError("OpenAI must not be called on the dashboard path")

    monkeypatch.setattr(ai_explanation_service.httpx, "Client", _boom)
    text, source = ai_explanation_service.generate_explanation(
        build_profile(),
        build_risk(),
        RecommendationCard(headline="Stay indoors now", summary="s", actions=["a"]),
        allow_llm=False,
        data_quality="complete",
        freshness="live",
    )
    assert source == "template_fallback"
    assert text


def test_classify_llm_failure_timeout() -> None:
    request = httpx.Request("POST", "https://api.openai.com/v1/chat/completions")
    exc = httpx.ReadTimeout("timeout", request=request)
    assert ai_explanation_service._classify_llm_failure(exc) == "llm_timeout"


def test_classify_llm_failure_network() -> None:
    request = httpx.Request("POST", "https://api.openai.com/v1/chat/completions")
    exc = httpx.ConnectError("network", request=request)
    assert ai_explanation_service._classify_llm_failure(exc) == "llm_network_error"


def test_classify_llm_failure_server_status() -> None:
    request = httpx.Request("POST", "https://api.openai.com/v1/chat/completions")
    response = httpx.Response(status_code=503, request=request)
    exc = httpx.HTTPStatusError("status", request=request, response=response)
    assert ai_explanation_service._classify_llm_failure(exc) == "llm_server_error"


def test_stale_data_blocks_llm(monkeypatch) -> None:
    monkeypatch.setattr(ai_explanation_service, "settings", _llm_settings())
    monkeypatch.setattr(ai_explanation_service, "ensure_prompt_version", lambda **kwargs: None)
    monkeypatch.setattr(ai_explanation_service, "save_explanation_event", lambda **kwargs: "event-1")

    def _boom(*args, **kwargs):
        raise AssertionError("OpenAI must not be called for stale data")

    monkeypatch.setattr(ai_explanation_service.httpx, "Client", _boom)
    text, source = ai_explanation_service.generate_explanation(
        build_profile(),
        build_risk(),
        RecommendationCard(headline="h", summary="s", actions=["a"]),
        freshness="stale",
        data_quality="complete",
    )
    assert source == "template_fallback"
    assert text


def test_unapproved_provider_blocks_llm(monkeypatch) -> None:
    monkeypatch.setattr(
        ai_explanation_service,
        "settings",
        _llm_settings(openai_base_url="https://evil.example/v1/chat/completions"),
    )
    monkeypatch.setattr(ai_explanation_service, "ensure_prompt_version", lambda **kwargs: None)
    monkeypatch.setattr(ai_explanation_service, "save_explanation_event", lambda **kwargs: "event-1")
    text, source = ai_explanation_service.generate_explanation(
        build_profile(),
        build_risk(),
        RecommendationCard(headline="h", summary="s", actions=["a"]),
        data_quality="complete",
        freshness="live",
    )
    assert source == "template_fallback"
    assert text


@pytest.mark.parametrize(
    "url",
    [
        "http://api.openai.com/v1/chat/completions",
        "https://user:password@api.openai.com/v1/chat/completions",
        "https://api.openai.com:8443/v1/chat/completions",
        "https://api.openai.com:invalid/v1/chat/completions",
        "https://[api.openai.com/v1/chat/completions",
        "https://api.openai.com\n/v1/chat/completions",
    ],
)
def test_unsafe_endpoint_falls_back_before_constructing_http_client(monkeypatch, url) -> None:
    clients_created = []
    events = []

    def unexpected_client(*args, **kwargs):
        clients_created.append((args, kwargs))
        raise AssertionError("Unsafe inference endpoint must not create an HTTP client")

    monkeypatch.setattr(ai_explanation_service, "settings", _llm_settings(openai_base_url=url))
    monkeypatch.setattr(ai_explanation_service, "ensure_prompt_version", lambda **kwargs: None)
    monkeypatch.setattr(ai_explanation_service, "save_explanation_event", lambda **kwargs: events.append(kwargs))
    monkeypatch.setattr(ai_explanation_service, "_openai_rate_limit_allowed", lambda profile_id: True)
    monkeypatch.setattr(ai_explanation_service.httpx, "Client", unexpected_client)

    text, source = ai_explanation_service.generate_explanation(
        build_profile(),
        build_risk(),
        RecommendationCard(headline="h", summary="s", actions=["a"]),
        data_quality="complete",
        freshness="live",
    )

    assert source == "template_fallback"
    assert text
    assert clients_created == []
    assert len(events) == 1
    assert events[0]["failure_reason"] == "unapproved_inference_provider"


def test_prompt_excludes_location_and_raw_health() -> None:
    payload = ai_explanation_service.build_prompt_payload(
        build_profile(),
        build_risk(),
        RecommendationCard(headline="h", summary="s", actions=["a"]),
        language="en",
        health_context=[
            "recovery_band_moderate",
            "lat=41.387912",
            "user_id=abc",
            "heart_rate=72",
            "sleep_raw=stream",
        ],
    )
    encoded = str(payload)
    assert "41.387912" not in encoded
    assert "user_id" not in encoded
    assert "heart_rate" not in encoded
    assert "sleep_raw" not in encoded
    assert payload["personal_health_observations"] == ["recovery_band_moderate"]
    assert "home_lat" not in encoded
    assert build_profile().home_lat is not None


def test_multilingual_fallback_es_it_fr() -> None:
    for language, needle in (("es", "riesgo"), ("it", "rischio"), ("fr", "risque")):
        text = ai_explanation_service._fallback_explanation(
            build_risk(),
            RecommendationCard(headline="h", summary="summary", actions=["hydrate"]),
            language,
        )
        assert needle in text.lower()
