"""Unit tests for scripts/release/post_deploy_api_smoke.py honesty gates."""

from __future__ import annotations

import argparse
import importlib.util
from pathlib import Path
from types import SimpleNamespace

ROOT = Path(__file__).resolve().parents[2]


def _load_smoke():
    path = ROOT / "scripts" / "release" / "post_deploy_api_smoke.py"
    spec = importlib.util.spec_from_file_location("post_deploy_api_smoke", path)
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def _ok_health(sha: str = "abc123def456") -> tuple[int, dict]:
    return 200, {"status": "ok", "deploy_git_sha": sha}


def _patch_parser(module, *, require_live_ai: bool) -> None:
    class _Parser:
        def add_argument(self, *args, **kwargs):  # noqa: ANN002, ANN003
            return None

        def parse_args(self):
            return SimpleNamespace(
                require_live_ai=require_live_ai,
                base_url="https://api.hiair.io",
                expect_sha="",
            )

    # Give the loaded script a private stand-in; never mutate the shared stdlib module.
    module.argparse = SimpleNamespace(ArgumentParser=lambda **kwargs: _Parser())


def test_smoke_parser_stub_leaves_shared_argparse_unchanged() -> None:
    real_parser = argparse.ArgumentParser
    module = _load_smoke()
    _patch_parser(module, require_live_ai=True)
    assert argparse.ArgumentParser is real_parser
    assert module.argparse.ArgumentParser().parse_args().require_live_ai is True


def test_require_live_ai_fails_without_admin_token(monkeypatch) -> None:
    module = _load_smoke()
    monkeypatch.delenv("NOTIFICATION_ADMIN_TOKEN", raising=False)

    def fake_get(url, headers=None):  # noqa: ANN001
        if url.endswith("/api/health"):
            return _ok_health()
        if "source=sample" in url:
            return 403, {"detail": "Sample environment data is not available"}
        if "source=cached" in url:
            return 200, {"source": "cached", "aqi": 40, "temperature_c": 20.0}
        if url.endswith("/api/privacy/export"):
            return 401, {"detail": "unauthorized"}
        raise AssertionError(f"unexpected url={url}")

    monkeypatch.setattr(module, "_get", fake_get)
    _patch_parser(module, require_live_ai=True)
    assert module.main() == 1


def test_without_require_live_ai_skips_when_admin_token_missing(monkeypatch) -> None:
    module = _load_smoke()
    monkeypatch.delenv("NOTIFICATION_ADMIN_TOKEN", raising=False)

    def fake_get(url, headers=None):  # noqa: ANN001
        if url.endswith("/api/health"):
            return _ok_health()
        if "source=sample" in url:
            return 403, {"detail": "Sample environment data is not available"}
        if "source=cached" in url:
            return 200, {"source": "live", "aqi": 41, "temperature_c": 21.0}
        if url.endswith("/api/privacy/export"):
            return 401, {"detail": "unauthorized"}
        raise AssertionError(f"unexpected url={url}")

    monkeypatch.setattr(module, "_get", fake_get)
    _patch_parser(module, require_live_ai=False)
    assert module.main() == 0


def test_smoke_fails_if_sample_source_served(monkeypatch) -> None:
    module = _load_smoke()
    monkeypatch.delenv("NOTIFICATION_ADMIN_TOKEN", raising=False)

    def fake_get(url, headers=None):  # noqa: ANN001
        if url.endswith("/api/health"):
            return _ok_health()
        if "source=sample" in url:
            return 200, {"source": "sample", "aqi": 1, "temperature_c": 20.0}
        raise AssertionError(f"unexpected url={url}")

    monkeypatch.setattr(module, "_get", fake_get)
    _patch_parser(module, require_live_ai=False)
    assert module.main() == 1


def test_container_restart_classifier_matches_cloudflare_proxy_errors() -> None:
    module = _load_smoke()
    assert module._is_transient_container_restart(
        500,
        "Failed to start container: The container is not running, consider calling start()",
    )
    assert module._is_transient_container_restart(
        502,
        "Error proxying request to container",
    )
    assert not module._is_transient_container_restart(500, {"detail": "internal planner failure"})
    assert not module._is_transient_container_restart(401, "container is not running")


def test_get_retries_container_restart_then_succeeds(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    class _Resp:
        status = 200

        def read(self) -> bytes:
            return b'{"status":"ok"}'

        def __enter__(self):
            return self

        def __exit__(self, *args):  # noqa: ANN002
            return False

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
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
        return _Resp()

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._get("https://api.hiair.io/api/observability/ai-summary")
    assert status == 200
    assert body == {"status": "ok"}
    assert calls["n"] == 3


def test_get_does_not_retry_application_500(monkeypatch) -> None:
    module = _load_smoke()
    calls = {"n": 0}

    def fake_urlopen(req, timeout=60, context=None):  # noqa: ANN001
        calls["n"] += 1
        raise module.urllib.error.HTTPError(
            req.full_url,
            500,
            "app error",
            hdrs=None,
            fp=_ErrorBody(b'{"detail":"internal planner failure"}'),
        )

    monkeypatch.setattr(module.urllib.request, "urlopen", fake_urlopen)
    monkeypatch.setattr(module.time, "sleep", lambda _seconds: None)
    status, body = module._get("https://api.hiair.io/api/air/day-plan")
    assert status == 500
    assert body == {"detail": "internal planner failure"}
    assert calls["n"] == 1


class _ErrorBody:
    def __init__(self, payload: bytes) -> None:
        self._payload = payload

    def read(self) -> bytes:
        return self._payload

    def close(self) -> None:
        return None
