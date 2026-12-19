"""Regression coverage for GitHub CLI read retries."""

from __future__ import annotations

import subprocess
import unittest
from unittest.mock import patch

try:
    from scripts.gh_cli_retry import is_transient_gh_error, run_gh_read
except ImportError:
    from gh_cli_retry import is_transient_gh_error, run_gh_read


class GhCliRetryTest(unittest.TestCase):
    def test_timeout_is_transient(self) -> None:
        error = subprocess.TimeoutExpired(cmd=["gh"], timeout=90)
        self.assertTrue(is_transient_gh_error(error))

    def test_tls_handshake_is_transient(self) -> None:
        error = subprocess.CalledProcessError(
            1,
            ["gh"],
            output='Post "https://api.github.com/graphql": net/http: TLS handshake timeout',
        )
        self.assertTrue(is_transient_gh_error(error))

    def test_auth_failure_is_not_retried(self) -> None:
        error = subprocess.CalledProcessError(1, ["gh"], output="HTTP 401: Bad credentials")
        self.assertFalse(is_transient_gh_error(error))

    def test_retries_transient_then_succeeds(self) -> None:
        sleeps: list[float] = []
        failure = subprocess.CalledProcessError(
            1,
            ["gh", "issue", "view", "4"],
            output="read: connection reset by peer",
        )
        with patch(
            f"{run_gh_read.__module__}.subprocess.check_output",
            side_effect=[failure, '{"ok": true}'],
        ) as mocked:
            result = run_gh_read(["gh", "issue", "view", "4"], sleeper=sleeps.append)
        self.assertEqual(result, '{"ok": true}')
        self.assertEqual(mocked.call_count, 2)
        self.assertEqual(sleeps, [2])

    def test_non_transient_error_raises_immediately(self) -> None:
        failure = subprocess.CalledProcessError(1, ["gh"], output="HTTP 401: Bad credentials")
        with patch(f"{run_gh_read.__module__}.subprocess.check_output", side_effect=failure) as mocked:
            with self.assertRaises(subprocess.CalledProcessError):
                run_gh_read(["gh", "issue", "view", "4"], sleeper=lambda _delay: None)
        self.assertEqual(mocked.call_count, 1)
