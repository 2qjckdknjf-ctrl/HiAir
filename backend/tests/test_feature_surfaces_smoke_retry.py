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


def test_request_retries_read_timeout_then_succeeds(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    class _Resp:
        status = 200

        def read(self) -> bytes:
            calls["n"] += 1
            if calls["n"] < 3:
                raise TimeoutError("The read operation timed out")
            return b'{"ok":true}'

        def __enter__(self):
            return self

        def __exit__(self, *args):  # noqa: ANN002
            return False

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        return _Resp()

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("GET", "https://api.hiair.io/api/air/current-risk")
    assert status == 200
    assert body == {"ok": True}
    assert calls["n"] == 3


def test_post_does_not_retry_read_timeout(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    class _Resp:
        status = 200

        def read(self) -> bytes:
            calls["n"] += 1
            raise TimeoutError("The read operation timed out")

        def __enter__(self):
            return self

        def __exit__(self, *args):  # noqa: ANN002
            return False

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        return _Resp()

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    try:
        module._request("POST", "https://api.hiair.io/api/profiles", body={"persona_type": "adult"})
    except TimeoutError as exc:
        assert "read operation timed out" in str(exc).lower()
    else:
        raise AssertionError("POST read timeout must fail without retry")
    assert calls["n"] == 1


def test_get_retries_remote_disconnect_then_succeeds(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    class _Resp:
        status = 200

        def read(self) -> bytes:
            return b'{"ok":true}'

        def __enter__(self):
            return self

        def __exit__(self, *args):  # noqa: ANN002
            return False

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        if calls["n"] < 3:
            raise ConnectionResetError("Remote end closed connection without response")
        return _Resp()

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("GET", "https://api.hiair.io/api/air/hazards")
    assert status == 200
    assert body == {"ok": True}
    assert calls["n"] == 3


def test_post_does_not_retry_remote_disconnect(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        raise ConnectionResetError("Remote end closed connection without response")

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    try:
        module._request("POST", "https://api.hiair.io/api/profiles", body={"persona_type": "adult"})
    except ConnectionResetError:
        pass
    else:
        raise AssertionError("POST remote disconnect must fail without retry")
    assert calls["n"] == 1


def test_post_retries_connect_timeout_then_succeeds(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    class _Resp:
        status = 200

        def read(self) -> bytes:
            return b'{"id":"profile-1"}'

        def __enter__(self):
            return self

        def __exit__(self, *args):  # noqa: ANN002
            return False

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        if calls["n"] < 3:
            raise TimeoutError("timed out")
        return _Resp()

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("POST", "https://api.hiair.io/api/profiles", body={"persona_type": "adult"})
    assert status == 200
    assert body == {"id": "profile-1"}
    assert calls["n"] == 3


def test_post_retries_handshake_timeout_then_succeeds(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    class _Resp:
        status = 200

        def read(self) -> bytes:
            return b'{"id":"profile-1"}'

        def __enter__(self):
            return self

        def __exit__(self, *args):  # noqa: ANN002
            return False

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        if calls["n"] < 3:
            raise TimeoutError("The handshake operation timed out")
        return _Resp()

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._request("POST", "https://api.hiair.io/api/profiles", body={"persona_type": "adult"})
    assert status == 200
    assert body == {"id": "profile-1"}
    assert calls["n"] == 3
