"""Keep pytest and local backend-gate DB work off production hosts."""

from __future__ import annotations

import os
from urllib.parse import urlparse

LOCAL_DB_HOSTS = frozenset({"localhost", "127.0.0.1", "::1"})


def database_url_host(url: str) -> str:
    parsed = urlparse(url)
    return (parsed.hostname or "").strip().lower()


def is_isolated_test_database_url(url: str) -> bool:
    return database_url_host(url) in LOCAL_DB_HOSTS


def remote_test_database_allowed() -> bool:
    return os.getenv("HIAIR_ALLOW_REMOTE_TEST_DATABASE", "").strip().lower() in {
        "1",
        "true",
        "yes",
    }


def assert_isolated_test_database(url: str, *, context: str) -> None:
    if is_isolated_test_database_url(url) or remote_test_database_allowed():
        return
    host = database_url_host(url) or "<missing-host>"
    raise RuntimeError(
        f"{context} refused non-isolated DATABASE_URL host {host}. "
        "Use localhost Postgres, or set HIAIR_ALLOW_REMOTE_TEST_DATABASE=1 "
        "only for an explicitly isolated remote database."
    )
