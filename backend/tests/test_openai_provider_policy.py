import importlib.util
import os
import subprocess
import sys
from pathlib import Path
from types import SimpleNamespace

import pytest
from app.core.settings import validate_runtime_settings
from app.services.openai_provider_policy import (
    assert_approved_openai_base_url,
    is_approved_openai_base_url,
)

APPROVED_URLS = (
    "https://api.openai.com/v1/chat/completions",
    "HTTPS://API.OPENAI.COM/v1/chat/completions",
    "https://api.openai.com:443/v1/chat/completions",
)
UNSAFE_URLS = (
    "http://api.openai.com/v1/chat/completions",
    "//api.openai.com/v1/chat/completions",
    "ftp://api.openai.com/v1/chat/completions",
    "https://api.openai.com:8443/v1/chat/completions",
    "https://user:password@api.openai.com/v1/chat/completions",
    "https://api.openai.com:invalid/v1/chat/completions",
    "https://api.openai.com:65536/v1/chat/completions",
    "https://api.openai.com\n/v1/chat/completions",
    "https://api.openai.com/\x00v1/chat/completions",
    "https://[api.openai.com/v1/chat/completions",
    "https://api.openai.com.evil.example/v1/chat/completions",
)


@pytest.mark.parametrize("url", APPROVED_URLS)
def test_approved_openai_https_endpoint(url: str) -> None:
    assert is_approved_openai_base_url(url)
    assert assert_approved_openai_base_url(url) == url


def test_rejects_unapproved_host() -> None:
    assert not is_approved_openai_base_url("https://evil.example/v1/chat/completions")
    with pytest.raises(ValueError, match="allowlist"):
        assert_approved_openai_base_url("https://evil.example/v1/chat/completions")


@pytest.mark.parametrize("url", UNSAFE_URLS)
def test_rejects_unsafe_endpoint_without_parser_exception(url: str) -> None:
    assert not is_approved_openai_base_url(url)
    with pytest.raises(ValueError, match="allowlist"):
        assert_approved_openai_base_url(url)


def _protected_settings(url: str) -> SimpleNamespace:
    return SimpleNamespace(
        app_env="production",
        jwt_secret="test-secret-with-sufficient-length",
        hiair_auth_provider="legacy",
        apple_store_verifier_mode="live",
        google_play_verifier_mode="disabled",
        subscription_provider="apple",
        openai_api_key="test-key",
        openai_base_url=url,
    )


@pytest.mark.parametrize("url", UNSAFE_URLS)
def test_protected_startup_rejects_unsafe_endpoint(url: str) -> None:
    with pytest.raises(RuntimeError, match="OPENAI_BASE_URL"):
        validate_runtime_settings(_protected_settings(url))


@pytest.mark.parametrize("url", APPROVED_URLS)
def test_protected_startup_accepts_approved_https_endpoint(url: str) -> None:
    validate_runtime_settings(_protected_settings(url))


def _preflight_url_results(url: str):
    path = Path(__file__).resolve().parents[1] / "scripts" / "check_env_security.py"
    spec = importlib.util.spec_from_file_location("check_env_security_openai", path)
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    results = module._run_checks(
        {"APP_ENV": "production", "OPENAI_API_KEY": "test-key", "OPENAI_BASE_URL": url}
    )
    return [item for item in results if "OPENAI_BASE_URL" in item.message]


@pytest.mark.parametrize("url", UNSAFE_URLS)
def test_deployment_preflight_rejects_unsafe_endpoint(url: str) -> None:
    assert [item.level for item in _preflight_url_results(url)] == ["ERROR"]


@pytest.mark.parametrize("url", APPROVED_URLS)
def test_deployment_preflight_accepts_approved_https_endpoint(url: str) -> None:
    assert [item.level for item in _preflight_url_results(url)] == ["OK"]


def test_deployment_preflight_cli_imports_without_pythonpath(tmp_path) -> None:
    script = Path(__file__).resolve().parents[1] / "scripts" / "check_env_security.py"
    result = subprocess.run(
        [sys.executable, str(script), "--help"],
        cwd=tmp_path,
        env={"PATH": os.defpath},
        capture_output=True,
        text=True,
        timeout=10,
        check=False,
    )
    assert result.returncode == 0, result.stderr
    assert "--strict" in result.stdout
