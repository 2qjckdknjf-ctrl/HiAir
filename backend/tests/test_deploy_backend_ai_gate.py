"""Run the actual release shell with local command doubles; never deploy or call DB."""

from __future__ import annotations

import json
import os
import shlex
import subprocess
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
SCRIPT = ROOT / "scripts" / "release" / "deploy_backend.sh"


def run_deploy(tmp_path, *, probe_exit=0, live_gate_exit=0):
    calls_path = tmp_path / "calls.jsonl"
    deployed_path = tmp_path / "deployed"
    python_stub = tmp_path / "python-stub"
    python_stub.write_text(
        f"#!{sys.executable}\n"
        "import json, os, sys\n"
        "with open(os.environ['PROBE_TEST_CALLS'], 'a') as stream:\n"
        "    stream.write(json.dumps(sys.argv[1:]) + '\\n')\n"
        "if sys.argv[1].endswith('seed_ai_live_probe.py'):\n"
        "    sys.exit(int(os.environ['PROBE_TEST_EXIT']))\n"
        "if '--require-live' in sys.argv:\n"
        "    sys.exit(int(os.environ['PROBE_TEST_LIVE_EXIT']))\n"
    )
    python_stub.chmod(0o700)
    result = subprocess.run(
        ["bash", str(SCRIPT), "production"],
        cwd=ROOT,
        env={
            "PATH": os.defpath,
            "APP_ENV": "production",
            "PYTHON_BIN": str(python_stub),
            "OPENAI_API_KEY": "test-only-key",
            "PROBE_TEST_CALLS": str(calls_path),
            "PROBE_TEST_EXIT": str(probe_exit),
            "PROBE_TEST_LIVE_EXIT": str(live_gate_exit),
            "HIAIR_DEPLOY_COMMAND": f"touch {shlex.quote(str(deployed_path))}",
        },
        capture_output=True,
        text=True,
        timeout=20,
        check=False,
    )
    calls = [json.loads(line) for line in calls_path.read_text().splitlines()]
    return result, calls, deployed_path.exists()


def test_successful_probe_requires_live_persistence_gate_before_deploy(tmp_path):
    result, calls, deployed = run_deploy(tmp_path)

    assert result.returncode == 0, result.stderr
    assert calls[-2:] == [
        ["backend/scripts/seed_ai_live_probe.py"],
        ["backend/scripts/check_ai_connection.py", "--require-live"],
    ]
    assert deployed


def test_only_no_profiles_exit_allows_explicit_unverified_bootstrap(tmp_path):
    result, calls, deployed = run_deploy(tmp_path, probe_exit=3)

    assert result.returncode == 0, result.stderr
    assert not any("--require-live" in call for call in calls)
    assert deployed
    assert "no profiles" in result.stdout
    assert "not verified" in result.stdout
    assert "already verified" not in result.stdout


@pytest.mark.parametrize("probe_exit", [1, 2, 7])
def test_probe_failures_stop_deploy_and_preserve_failure_exit(tmp_path, probe_exit):
    result, calls, deployed = run_deploy(tmp_path, probe_exit=probe_exit)

    assert result.returncode == probe_exit
    assert not any("--require-live" in call for call in calls)
    assert not deployed
    assert "no profiles" not in result.stdout
    assert "failed" in result.stderr


def test_live_persistence_failure_stops_deploy(tmp_path):
    result, calls, deployed = run_deploy(tmp_path, live_gate_exit=9)

    assert result.returncode == 9
    assert calls[-1] == ["backend/scripts/check_ai_connection.py", "--require-live"]
    assert not deployed
