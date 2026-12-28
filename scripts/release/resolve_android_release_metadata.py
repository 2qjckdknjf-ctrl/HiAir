"""Resolve a Play versionCode only from a fresh highest-used inventory."""
from __future__ import annotations

import json
import os
import re
from pathlib import Path

MAX_CODE = 2_100_000_000


def code_value(value, name, *, allow_zero=False):
    if not re.fullmatch(r"[0-9]+", str(value)):
        raise ValueError(f"{name} must be a non-negative integer")
    code = int(value)
    if not (0 if allow_zero else 1) <= code <= MAX_CODE:
        raise ValueError(f"{name} is outside the Play versionCode range")
    return code


def resolve(train, env):
    name = env.get("INPUT_VERSION_NAME") or train["android_version_name"]
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9.+_-]{0,49}", name):
        raise ValueError("Invalid release version name")
    known_used = code_value(
        train.get("android_last_confirmed_used_version_code", train["android_version_code"]),
        "Confirmed used code",
        allow_zero=True,
    )
    ready = env.get("PUBLISH_READY")
    if ready not in ("true", "false"):
        raise ValueError("Missing or invalid publish readiness")
    raw_floor = (env.get("INPUT_PLAY_HIGHEST_VERSION_CODE") or "").strip()
    if not raw_floor:
        raise ValueError(
            "Fresh Play inventory is required before naming the next versionCode"
        )
    observed = code_value(raw_floor, "Play inventory code", allow_zero=True)
    if observed < known_used:
        raise ValueError("Play inventory is stale: below confirmed used code")
    minimum = observed + 1
    if minimum > MAX_CODE:
        raise ValueError("No versionCode remains within the Play limit")
    explicit = (env.get("INPUT_VERSION_CODE") or "").strip()
    candidate = code_value(explicit, "Requested version code") if explicit else minimum
    if candidate <= observed or candidate < known_used + 1:
        raise ValueError(
            f"Requested versionCode {candidate} is not newer than used floor {observed}"
        )
    track = env.get("INPUT_TRACK") or "internal"
    status = env.get("INPUT_STATUS") or "completed"
    if track not in ("internal", "alpha", "beta", "production") or status not in (
        "completed",
        "draft",
        "inProgress",
        "halted",
    ):
        raise ValueError("Invalid release track/status")
    return {
        "version_name": name,
        "version_code": candidate,
        "track": track,
        "status": status,
    }


def main():
    root = Path(__file__).resolve().parents[2]
    train = json.loads((root / "docs/release/RELEASE_TRAIN.json").read_text())
    try:
        values = resolve(train, os.environ)
    except (ValueError, KeyError) as exc:
        raise SystemExit(str(exc)) from exc
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        for key, value in values.items():
            output.write(f"{key}={value}\n")


if __name__ == "__main__":
    main()
