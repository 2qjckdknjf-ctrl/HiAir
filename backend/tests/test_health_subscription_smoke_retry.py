"""Unit tests for production health/subscription smoke transport retries."""

from __future__ import annotations

import importlib.util
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def _load_smoke(filename: str, module_name: str):
    path = ROOT / "scripts" / "release" / filename
    spec = importlib.util.spec_from_file_location(module_name, path)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"unable to load {filename}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class _Resp:
    status = 200

    def __init__(self, payload: bytes, fail_reads: int = 0) -> None:
        self._payload = payload
        self._fail_reads = fail_reads
        self.reads = 0

    def read(self) -> bytes:
        self.reads += 1
        if self.reads <= self._fail_reads:
            raise TimeoutError("The read operation timed out")
        return self._payload

    def __enter__(self):
        return self

    def __exit__(self, *args):  # noqa: ANN002
        return False


class _ErrorBody:
    def __init__(self, payload: bytes) -> None:
        self._payload = payload

    def read(self) -> bytes:
        return self._payload

    def close(self) -> None:
        return None


def test_health_request_retries_read_timeout_then_succeeds(monkeypatch) -> None:
    module = _load_smoke("health_intelligence_production_smoke.py", "health_intelligence_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        fail_reads = 1 if calls["n"] < 3 else 0
        return _Resp(b'{"ok":true}', fail_reads=fail_reads)

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("GET", "https://api.hiair.io/api/v1/health/insights")
    assert status == 200
    assert body == {"ok": True}
    assert calls["n"] == 3


def test_health_post_retries_connect_timeout_then_succeeds(monkeypatch) -> None:
    module = _load_smoke("health_intelligence_production_smoke.py", "health_intelligence_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        if calls["n"] < 3:
            raise TimeoutError("timed out")
        return _Resp(b'{"ok":true}')

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("POST", "https://api.hiair.io/api/v1/health/sync")
    assert status == 200
    assert body == {"ok": True}
    assert calls["n"] == 3


def test_subscription_post_retries_connect_timeout_then_succeeds(monkeypatch) -> None:
    module = _load_smoke("subscription_production_smoke.py", "subscription_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=30, context=None):  # noqa: ANN001
        calls["n"] += 1
        if calls["n"] < 3:
            raise TimeoutError("Connection timed out")
        return _Resp(b'{"ok":true}')

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("POST", "https://example.supabase.co/auth/v1/signup")
    assert status == 200
    assert body == {"ok": True}
    assert calls["n"] == 3


def test_health_request_retries_handshake_timeout_then_succeeds(monkeypatch) -> None:
    module = _load_smoke("health_intelligence_production_smoke.py", "health_intelligence_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        if calls["n"] < 3:
            raise TimeoutError("The handshake operation timed out")
        return _Resp(b'{"ok":true}')

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("POST", "https://api.hiair.io/api/v1/health/sync")
    assert status == 200
    assert body == {"ok": True}
    assert calls["n"] == 3


def test_health_post_does_not_retry_read_timeout(monkeypatch) -> None:
    module = _load_smoke("health_intelligence_production_smoke.py", "health_intelligence_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        return _Resp(b'{"ok":true}', fail_reads=1)

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    try:
        module._request("POST", "https://api.hiair.io/api/profiles")
    except TimeoutError as exc:
        assert "read operation timed out" in str(exc).lower()
    else:
        raise AssertionError("POST read timeout must fail without retry")
    assert calls["n"] == 1


def test_subscription_post_does_not_retry_read_timeout(monkeypatch) -> None:
    module = _load_smoke("subscription_production_smoke.py", "subscription_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=30, context=None):  # noqa: ANN001
        calls["n"] += 1
        return _Resp(b'{"ok":true}', fail_reads=1)

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    try:
        module._request("POST", "https://example.supabase.co/auth/v1/signup")
    except TimeoutError as exc:
        assert "read operation timed out" in str(exc).lower()
    else:
        raise AssertionError("signup POST read timeout must fail without retry")
    assert calls["n"] == 1


def test_health_post_does_not_retry_connection_reset(monkeypatch) -> None:
    module = _load_smoke("health_intelligence_production_smoke.py", "health_intelligence_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        raise TimeoutError("Connection reset by peer")

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    try:
        module._request("POST", "https://api.hiair.io/api/v1/health/sync")
    except TimeoutError as exc:
        assert "connection reset" in str(exc).lower()
    else:
        raise AssertionError("POST connection reset must fail without retry")
    assert calls["n"] == 1


def test_health_get_retries_remote_disconnect_then_succeeds(monkeypatch) -> None:
    module = _load_smoke("health_intelligence_production_smoke.py", "health_intelligence_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        if calls["n"] < 3:
            raise ConnectionResetError("Remote end closed connection without response")
        return _Resp(b'{"ok":true}')

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("GET", "https://api.hiair.io/api/v1/health/insights")
    assert status == 200
    assert body == {"ok": True}
    assert calls["n"] == 3


def test_health_post_does_not_retry_remote_disconnect(monkeypatch) -> None:
    module = _load_smoke("health_intelligence_production_smoke.py", "health_intelligence_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        raise ConnectionResetError("Remote end closed connection without response")

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    try:
        module._request("POST", "https://api.hiair.io/api/profiles")
    except ConnectionResetError:
        pass
    else:
        raise AssertionError("POST remote disconnect must fail without retry")
    assert calls["n"] == 1


def test_health_request_does_not_retry_application_500(monkeypatch) -> None:
    module = _load_smoke("health_intelligence_production_smoke.py", "health_intelligence_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        raise module.urllib.error.HTTPError(
            req.full_url,
            500,
            "app error",
            hdrs=None,
            fp=_ErrorBody(b'{"detail":"internal health failure"}'),
        )

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("GET", "https://api.hiair.io/api/v1/health/summary")
    assert status == 500
    assert body == {"detail": "internal health failure"}
    assert calls["n"] == 1


def test_subscription_request_retries_container_restart_then_succeeds(monkeypatch) -> None:
    module = _load_smoke("subscription_production_smoke.py", "subscription_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=30, context=None):  # noqa: ANN001
        calls["n"] += 1
        if calls["n"] < 3:
            raise module.urllib.error.HTTPError(
                req.full_url,
                500,
                "container restart",
                hdrs=None,
                fp=_ErrorBody(
                    b"Failed to start container: The container is not running, consider calling start()"
                ),
            )
        return _Resp(b'{"status":"ok"}')

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("GET", "https://api.hiair.io/api/health")
    assert status == 200
    assert body == {"status": "ok"}
    assert calls["n"] == 3


def test_subscription_request_does_not_retry_application_500(monkeypatch) -> None:
    module = _load_smoke("subscription_production_smoke.py", "subscription_production_smoke")
    calls = {"n": 0}

    def fake_urlopen(req, timeout=30, context=None):  # noqa: ANN001
        calls["n"] += 1
        raise module.urllib.error.HTTPError(
            req.full_url,
            500,
            "app error",
            hdrs=None,
            fp=_ErrorBody(b'{"detail":"internal subscription failure"}'),
        )

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("GET", "https://api.hiair.io/api/subscriptions/me")
    assert status == 500
    assert body == {"detail": "internal subscription failure"}
    assert calls["n"] == 1
