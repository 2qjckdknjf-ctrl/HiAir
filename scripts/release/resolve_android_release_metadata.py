"""Resolve a Play versionCode only from a fresh highest-used inventory."""
from __future__ import annotations

import base64
import json
import os
import re
import subprocess
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

MAX_CODE = 2_100_000_000
PLAY_SCOPE = "https://www.googleapis.com/auth/androidpublisher"
PLAY_API = "https://androidpublisher.googleapis.com/androidpublisher/v3/applications"
TOKEN_URL = "https://oauth2.googleapis.com/token"
PLAY_HOSTS = {"oauth2.googleapis.com", "androidpublisher.googleapis.com"}
PLAY_PACKAGE_NAME = "com.hiair"
RETIRED_TAG_EVENT = (
    "Tag-triggered Android releases are retired; dispatch workflow_dispatch "
    "with a fresh Play inventory"
)


def code_value(value, name, *, allow_zero=False):
    if not re.fullmatch(r"[0-9]+", str(value)):
        raise ValueError(f"{name} must be a non-negative integer")
    code = int(value)
    if not (0 if allow_zero else 1) <= code <= MAX_CODE:
        raise ValueError(f"{name} is outside the Play versionCode range")
    return code


def _b64url(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def _sign_rs256(message, private_key_pem):
    with tempfile.TemporaryDirectory() as tmp:
        key_path = Path(tmp) / "play-sa.pem"
        key_path.write_text(private_key_pem)
        key_path.chmod(0o600)
        signed = subprocess.run(
            ["openssl", "dgst", "-sha256", "-sign", str(key_path)],
            input=message,
            capture_output=True,
            check=False,
        )
    if signed.returncode != 0 or not signed.stdout:
        raise ValueError("Unable to sign Play inventory credentials")
    return signed.stdout


def _load_service_account(raw):
    text = (raw or "").strip()
    if not text:
        raise ValueError("Play service account JSON is required to refresh inventory")
    if text.startswith("{"):
        data = json.loads(text)
    else:
        path = Path(text)
        if not path.exists():
            raise ValueError("Play service account JSON is required to refresh inventory")
        data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict):
        raise ValueError("Play service account JSON must be an object")
    email = data.get("client_email")
    key = data.get("private_key")
    if not isinstance(email, str) or not email.strip():
        raise ValueError("Play service account JSON missing client_email")
    if not isinstance(key, str) or not key.strip():
        raise ValueError("Play service account JSON missing private_key")
    return {"client_email": email.strip(), "private_key": key}


def _http_json(url, *, method="GET", token=None, body=None, form=None):
    headers = {"Accept": "application/json"}
    data = None
    if token:
        headers["Authorization"] = f"Bearer {token}"
    if form is not None:
        data = urllib.parse.urlencode(form).encode()
        headers["Content-Type"] = "application/x-www-form-urlencoded"
    elif body is not None:
        data = json.dumps(body).encode()
        headers["Content-Type"] = "application/json"
    parsed = urllib.parse.urlparse(url)
    if parsed.scheme != "https" or parsed.hostname not in PLAY_HOSTS:
        raise ValueError("Play inventory request refused")
    request = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(request, timeout=20) as response:
            payload = response.read()
    except urllib.error.HTTPError as exc:
        raise ValueError(f"Play inventory request failed ({exc.code})") from exc
    except urllib.error.URLError as exc:
        raise ValueError("Play inventory request failed") from exc
    if not payload:
        return {}
    parsed = json.loads(payload.decode())
    if not isinstance(parsed, dict):
        raise ValueError("Play inventory response is invalid")
    return parsed


def play_access_token(service_account):
    now = int(time.time())
    header = _b64url(json.dumps({"alg": "RS256", "typ": "JWT"}, separators=(",", ":")).encode())
    claims = _b64url(
        json.dumps(
            {
                "iss": service_account["client_email"],
                "scope": PLAY_SCOPE,
                "aud": TOKEN_URL,
                "iat": now,
                "exp": now + 3600,
            },
            separators=(",", ":"),
        ).encode()
    )
    signing_input = f"{header}.{claims}".encode()
    assertion = (
        f"{header}.{claims}."
        f"{_b64url(_sign_rs256(signing_input, service_account['private_key']))}"
    )
    token = _http_json(
        TOKEN_URL,
        method="POST",
        form={
            "grant_type": "urn:ietf:params:oauth:grant-type:jwt-bearer",
            "assertion": assertion,
        },
    ).get("access_token")
    if not isinstance(token, str) or not token:
        raise ValueError("Play inventory token exchange failed")
    return token


def _collect_listed_codes(payload, key, codes):
    rows = payload.get(key) or []
    if not isinstance(rows, list):
        raise ValueError("Play inventory response is invalid")
    for row in rows:
        if not isinstance(row, dict):
            raise ValueError("Play inventory response is invalid")
        if row.get("versionCode") is not None:
            codes.add(code_value(row["versionCode"], "Play inventory code", allow_zero=True))
        for value in row.get("versionCodes") or []:
            codes.add(code_value(value, "Play inventory code", allow_zero=True))
        for release in row.get("releases") or []:
            if not isinstance(release, dict):
                raise ValueError("Play inventory response is invalid")
            for value in release.get("versionCodes") or []:
                codes.add(code_value(value, "Play inventory code", allow_zero=True))


def fetch_play_highest_used(service_account_json, package_name="com.hiair"):
    """Read highest used versionCode from a temporary Play edit. Does not upload."""
    if package_name != PLAY_PACKAGE_NAME:
        raise ValueError("Play inventory package is not allowed")
    account = _load_service_account(service_account_json)
    token = play_access_token(account)
    package = urllib.parse.quote(package_name, safe="")
    edit = _http_json(
        f"{PLAY_API}/{package}/edits",
        method="POST",
        token=token,
        body={},
    )
    edit_id = edit.get("id")
    if not isinstance(edit_id, str) or not edit_id:
        raise ValueError("Play inventory edit was not created")
    codes = set()
    quoted_edit = urllib.parse.quote(edit_id, safe="")
    try:
        _collect_listed_codes(
            _http_json(f"{PLAY_API}/{package}/edits/{quoted_edit}/bundles", token=token),
            "bundles",
            codes,
        )
        _collect_listed_codes(
            _http_json(f"{PLAY_API}/{package}/edits/{quoted_edit}/apks", token=token),
            "apks",
            codes,
        )
        _collect_listed_codes(
            _http_json(f"{PLAY_API}/{package}/edits/{quoted_edit}/tracks", token=token),
            "tracks",
            codes,
        )
    finally:
        _http_json(
            f"{PLAY_API}/{package}/edits/{quoted_edit}",
            method="DELETE",
            token=token,
        )
    if not codes:
        raise ValueError("Play inventory returned no used versionCode")
    return max(codes)


def require_supported_release_event(env):
    event = (env.get("GITHUB_EVENT_NAME") or env.get("EVENT_NAME") or "").strip()
    if event in ("push", "create"):
        raise ValueError(RETIRED_TAG_EVENT)
    if event and event != "workflow_dispatch":
        raise ValueError(
            "Android release metadata requires workflow_dispatch with a fresh Play inventory"
        )


def prepare_execution_inventory(env, fetch_live=fetch_play_highest_used):
    """Bind a dispatch snapshot to live Play inventory at execution time."""
    prepared = dict(env)
    require_supported_release_event(prepared)
    operator = (prepared.get("INPUT_PLAY_HIGHEST_VERSION_CODE") or "").strip()
    if not operator:
        raise ValueError(
            "Fresh Play inventory is required before naming the next versionCode"
        )
    credentials = (prepared.get("GOOGLE_PLAY_SERVICE_ACCOUNT_JSON") or "").strip()
    ready = prepared.get("PUBLISH_READY")
    if not credentials:
        if ready == "true":
            raise ValueError(
                "Play credentials are required to refresh inventory at execution"
            )
        return prepared
    live = fetch_live(
        credentials,
        prepared.get("PLAY_PACKAGE_NAME") or PLAY_PACKAGE_NAME,
    )
    live_code = code_value(live, "Live Play inventory code", allow_zero=True)
    operator_code = code_value(operator, "Play inventory code", allow_zero=True)
    if operator_code != live_code:
        raise ValueError(
            "Play inventory is stale: dispatch snapshot does not match execution inventory"
        )
    prepared["INPUT_PLAY_HIGHEST_VERSION_CODE"] = str(live_code)
    prepared["LIVE_PLAY_HIGHEST_VERSION_CODE"] = str(live_code)
    return prepared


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
        env = prepare_execution_inventory(os.environ)
        values = resolve(train, env)
    except (ValueError, KeyError, json.JSONDecodeError) as exc:
        raise SystemExit(str(exc)) from exc
    with open(os.environ["GITHUB_OUTPUT"], "a") as output:
        for key, value in values.items():
            output.write(f"{key}={value}\n")


if __name__ == "__main__":
    main()
