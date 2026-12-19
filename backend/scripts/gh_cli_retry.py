"""Retry GitHub CLI reads that fail on transient TLS or network errors."""

from __future__ import annotations

import subprocess
import time

TRANSIENT_MARKERS = (
    "tls handshake timeout",
    "connection reset",
    "operation timed out",
    "i/o timeout",
    "temporary failure",
    "connection refused",
    "network is unreachable",
    "unexpected eof",
    "http 502",
    "http 503",
    "http 504",
)


def _detail(error: Exception) -> str:
    if isinstance(error, subprocess.TimeoutExpired):
        output = error.output or ""
        if isinstance(output, bytes):
            output = output.decode("utf-8", errors="replace")
        return f"timed out {output}".lower()
    if isinstance(error, subprocess.CalledProcessError):
        output = error.output or ""
        if isinstance(output, bytes):
            output = output.decode("utf-8", errors="replace")
        return str(output).lower()
    return str(error).lower()


def is_transient_gh_error(error: Exception) -> bool:
    if isinstance(error, subprocess.TimeoutExpired):
        return True
    detail = _detail(error)
    return any(marker in detail for marker in TRANSIENT_MARKERS)


def run_gh_read(
    cmd: list[str],
    *,
    attempts: int = 4,
    timeout: float = 90.0,
    sleeper=time.sleep,
) -> str:
    last_error: Exception | None = None
    for attempt in range(1, attempts + 1):
        try:
            return subprocess.check_output(
                cmd,
                text=True,
                timeout=timeout,
                stderr=subprocess.STDOUT,
            ).strip()
        except (subprocess.CalledProcessError, subprocess.TimeoutExpired) as error:
            last_error = error
            if attempt == attempts or not is_transient_gh_error(error):
                raise
            sleeper(min(2 ** attempt, 8))
    if last_error is None:
        raise RuntimeError("GitHub CLI read retry loop exited without a result")
    raise last_error
