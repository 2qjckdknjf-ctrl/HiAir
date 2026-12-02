#!/usr/bin/env python3
"""Persist one live LLM explanation event for observability gate verification."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.services import (
    ai_explanation_service,
    air_environment_service,
    air_recommendation_engine,
    air_repository,
    air_risk_engine,
)
from app.services.db import get_connection

EXIT_NO_PROFILES = 3


class NoProfilesFound(RuntimeError):
    """The empty-profile bootstrap case, distinct from a failed live probe."""


def _resolve_profile_id(explicit: str | None) -> str:
    if explicit:
        return explicit
    with get_connection() as conn, conn.cursor() as cur:
        cur.execute(
            """
            SELECT id::text AS id
            FROM profiles
            ORDER BY created_at DESC NULLS LAST
            LIMIT 1
            """
        )
        row = cur.fetchone()
    if row is None:
        raise NoProfilesFound("No profiles found")
    raw = row["id"]
    return raw.decode() if isinstance(raw, bytes) else str(raw)


def main() -> int:
    parser = argparse.ArgumentParser(description="Seed one live LLM ai_explanation_events row.")
    parser.add_argument("--profile-id", default=None, help="Optional profile UUID to attach the event to.")
    args = parser.parse_args()

    try:
        profile_id = _resolve_profile_id(args.profile_id)
        profile = air_repository.get_profile_context(profile_id)
        if profile is None:
            print("verdict=FAIL reason=profile_not_found")
            return 1

        environment = air_environment_service.load_environment(profile, force_refresh=True)
        print(f"data_quality={environment.data_quality} freshness={environment.freshness}")
        # A release probe must use complete observed facts. The shared resolver
        # derives freshness from provenance and the original observation time.
        if (
            environment.source not in {"live", "cached"}
            or environment.data_quality != "complete"
            or environment.freshness not in {"live", "cached"}
        ):
            print("verdict=FAIL reason=environment_not_eligible")
            return 1

        risk = air_risk_engine.evaluate_risk(profile, environment)
        recommendation = air_recommendation_engine.generate_recommendation(profile, risk, language="ru")
        _, source = ai_explanation_service.generate_explanation(
            profile=profile,
            risk=risk,
            recommendation=recommendation,
            language="ru",
            risk_assessment_id=None,
            data_quality=environment.data_quality,
            freshness=environment.freshness,
            require_event_persistence=True,
        )
        print(f"explanationSource={source}")
        if source != "llm":
            print("verdict=FAIL reason=llm_fallback")
            return 1
        print("verdict=PASS")
        return 0
    except NoProfilesFound:
        print("verdict=SKIP reason=no_profiles")
        return EXIT_NO_PROFILES
    except Exception as exc:  # noqa: BLE001 - report a sanitized failing CLI result
        # Exception details can contain connection strings or personal context.
        print(f"verdict=FAIL reason=probe_error error_type={type(exc).__name__}")
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
