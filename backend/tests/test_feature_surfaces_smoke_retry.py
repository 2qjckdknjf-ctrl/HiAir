"""Unit tests for production feature-surface smoke auth retry."""

from __future__ import annotations

import importlib.util
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def _load_smoke():
    path = ROOT / "scripts" / "release" / "smoke_feature_surfaces_prod.py"
    spec = importlib.util.spec_from_file_location("smoke_feature_surfaces_prod", path)
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_auth_retry_recovers_from_transient_401(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    def _fake_request(method, url, *, headers=None, body=None):
        calls["n"] += 1
        if calls["n"] < 3:
            return 401, {"detail": "Invalid or expired token"}
        return 200, {"id": "profile-1"}

    monkeypatch.setattr(module, "_request", _fake_request)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request_with_auth_retry("POST", "https://api.hiair.io/api/profiles")
    assert status == 200
    assert body == {"id": "profile-1"}
    assert calls["n"] == 3


def test_auth_retry_stops_on_non_401(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    def _fake_request(method, url, *, headers=None, body=None):
        calls["n"] += 1
        return 403, {"detail": "Forbidden"}

    monkeypatch.setattr(module, "_request", _fake_request)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request_with_auth_retry("GET", "https://api.hiair.io/api/places")
    assert status == 403
    assert body == {"detail": "Forbidden"}
    assert calls["n"] == 1


def test_retry_recovers_from_container_restart_500(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    def _fake_request(method, url, *, headers=None, body=None):
        calls["n"] += 1
        if calls["n"] < 3:
            return 500, "Error proxying request to container: The container is not running, consider calling start()"
        return 402, {"detail": "Premium required"}

    monkeypatch.setattr(module, "_request", _fake_request)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request_with_auth_retry("GET", "https://api.hiair.io/api/air/day-plan")
    assert status == 402
    assert body == {"detail": "Premium required"}
    assert calls["n"] == 3


def test_retry_does_not_mask_application_500(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    def _fake_request(method, url, *, headers=None, body=None):
        calls["n"] += 1
        return 500, {"detail": "internal planner failure"}

    monkeypatch.setattr(module, "_request", _fake_request)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request_with_auth_retry("GET", "https://api.hiair.io/api/air/day-plan")
    assert status == 500
    assert body == {"detail": "internal planner failure"}
    assert calls["n"] == 1
