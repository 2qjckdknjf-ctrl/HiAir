"""Approved final-inference provider allowlist for LLM explanations."""

from __future__ import annotations

from urllib.parse import urlparse

# Primary-source OpenAI Chat Completions HTTPS endpoints only.
# Additional hosts require an explicit product decision + privacy review.
APPROVED_OPENAI_BASE_URL_HOSTS = frozenset(
    {
        "api.openai.com",
    }
)


def normalize_openai_base_url(url: str) -> str:
    return (url or "").strip()


def openai_base_url_host(url: str) -> str:
    try:
        parsed = urlparse(normalize_openai_base_url(url))
        return (parsed.hostname or "").lower()
    except ValueError:
        return ""


def is_approved_openai_base_url(url: str) -> bool:
    normalized = normalize_openai_base_url(url)
    # urlparse removes some embedded control characters. Reject those rather
    # than authorizing a different URL from the configured HTTP request.
    if any(ord(character) < 32 or ord(character) == 127 for character in normalized):
        return False
    try:
        parsed = urlparse(normalized)
        return (
            parsed.scheme == "https"
            and (parsed.hostname or "").lower() in APPROVED_OPENAI_BASE_URL_HOSTS
            and parsed.port in (None, 443)
            and parsed.username is None
            and parsed.password is None
        )
    except ValueError:
        # Malformed authorities and ports must fail closed, including at
        # runtime where deterministic explanations remain available.
        return False


def assert_approved_openai_base_url(url: str) -> str:
    normalized = normalize_openai_base_url(url)
    if not is_approved_openai_base_url(normalized):
        raise ValueError(
            "OPENAI_BASE_URL must use the approved HTTPS inference allowlist "
            "without URL credentials or a non-standard port "
            f"(got host={openai_base_url_host(normalized)!r})"
        )
    return normalized
