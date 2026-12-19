"""Pytest and local gate must refuse production database hosts."""

from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

import pytest

from app.core.db_isolation import (
    assert_isolated_test_database,
    is_isolated_test_database_url,
)
from app.core.settings import running_under_pytest, should_load_local_dotenv

BACKEND_ROOT = Path(__file__).resolve().parents[1]
REMOTE_POOLER = "postgresql://u:p@aws-1-eu-central-1.pooler.supabase.com:5432/postgres"


def test_localhost_urls_are_isolated() -> None:
    assert is_isolated_test_database_url("postgresql://hiair:hiair@localhost:5432/hiair")
    assert is_isolated_test_database_url("postgresql://hiair:hiair@127.0.0.1:5432/hiair")


def test_supabase_pooler_is_not_isolated() -> None:
    assert not is_isolated_test_database_url(REMOTE_POOLER)


def test_assert_refuses_remote_without_override(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.delenv("HIAIR_ALLOW_REMOTE_TEST_DATABASE", raising=False)
    with pytest.raises(RuntimeError, match="refused non-isolated DATABASE_URL"):
        assert_isolated_test_database(REMOTE_POOLER, context="pytest")


def test_pytest_skips_local_dotenv() -> None:
    assert running_under_pytest()
    assert should_load_local_dotenv() is False


def test_pytest_session_refuses_remote_database_url() -> None:
    env = os.environ.copy()
    env["DATABASE_URL"] = REMOTE_POOLER
    env.pop("HIAIR_ALLOW_REMOTE_TEST_DATABASE", None)
    result = subprocess.run(
        [
            sys.executable,
            "-m",
            "pytest",
            "tests/test_pytest_db_isolation.py::test_localhost_urls_are_isolated",
            "--no-cov",
            "-q",
        ],
        cwd=BACKEND_ROOT,
        env=env,
        capture_output=True,
        text=True,
    )
    assert result.returncode == 2, result.stdout + result.stderr
    combined = result.stdout + result.stderr
    assert "refused non-isolated DATABASE_URL" in combined
    assert "pooler.supabase.com" in combined


def test_backend_gate_refuses_remote_database_url() -> None:
    env = os.environ.copy()
    env["DATABASE_URL"] = REMOTE_POOLER
    env.pop("HIAIR_ALLOW_REMOTE_TEST_DATABASE", None)
    result = subprocess.run(
        [sys.executable, "scripts/run_backend_gate.py"],
        cwd=BACKEND_ROOT,
        env=env,
        capture_output=True,
        text=True,
    )
    assert result.returncode == 2, result.stdout + result.stderr
    assert "backend gate refused non-isolated DATABASE_URL" in (result.stdout + result.stderr)
