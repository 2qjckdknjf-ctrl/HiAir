#!/usr/bin/env python3
"""Semantic validation helpers for Android store screenshot capture."""

from __future__ import annotations

import re
import xml.etree.ElementTree as ET
from dataclasses import dataclass
from typing import Iterable

PACKAGE = "com.hiair"

CRASH_PATTERNS = (
    re.compile(r"has stopped", re.I),
    re.compile(r"keeps stopping", re.I),
    re.compile(r"isn't responding", re.I),
    re.compile(r"Application Error", re.I),
    re.compile(r"Process system isn't responding", re.I),
)

LAUNCHER_HINTS = (
    "com.google.android.apps.nexuslauncher",
    "com.android.launcher",
    "launcher3",
)

ERROR_HINTS = (
    "common.error.title",
    "connection",
    "Unable to connect",
    "Catalog unavailable",
    "prices are unavailable",
    "catalog_unavailable",
    "taxonomy_failed",
    "insights.loading",
    "symptoms.taxonomy_loading",
)

STORE_COPY_FORBIDDEN = (
    "health connect: demo",
    "health connect: демо",
    "localhost",
    "127.0.0.1",
)

PAYWALL_UNAVAILABLE_HINTS = (
    "prices are unavailable",
    "catalog_unavailable",
    "Google Play prices",
)

PROGRESS_OVERFLOW = re.compile(r"\b(\d{2,})/(\d+)\b")

RAW_KEY = re.compile(r"^[a-z][a-z0-9_]*(\.[a-z0-9_]+)+$")
SCREEN_MARKER = re.compile(r"^screen\.[a-z]+\.root$")
READINESS_MARKER = re.compile(r"^store\.[a-z]+\.ready$")
CONTENT_ROOT_MARKER = re.compile(r"^store\.[a-z]+\.content_root$")
GEOMETRY_MARKER = re.compile(r"^geometry\.[a-z0-9_]+(\.[a-z0-9_]+)+$")


@dataclass
class ValidationResult:
    ok: bool
    detected_marker: str | None
    foreground_package: str | None
    errors: list[str]

    def to_dict(self) -> dict:
        return {
            "semantic_validation_ok": self.ok,
            "detected_marker": self.detected_marker,
            "foreground_package": self.foreground_package,
            "errors": self.errors,
        }


def _local(tag: str) -> str:
    return tag.split("}")[-1] if "}" in tag else tag


def iter_nodes(root: ET.Element) -> Iterable[ET.Element]:
    yield root
    for child in root.iter():
        yield child


def find_marker(root: ET.Element, expected: str) -> str | None:
    for node in iter_nodes(root):
        for attr in ("content-desc", "resource-id", "text"):
            val = node.attrib.get(attr, "").strip()
            if val == expected:
                return expected
    return None


def collect_visible_text(root: ET.Element) -> list[str]:
    texts: list[str] = []
    for node in iter_nodes(root):
        for attr in ("text", "content-desc"):
            val = node.attrib.get(attr, "").strip()
            if val:
                texts.append(val)
    return texts


def validate_hierarchy(
    xml_text: str,
    *,
    expected_marker: str,
    foreground_package: str | None,
    allow_loading: bool = False,
) -> ValidationResult:
    errors: list[str] = []
    detected: str | None = None

    if foreground_package != PACKAGE:
        errors.append(f"foreground package expected {PACKAGE}, got {foreground_package}")

    try:
        root = ET.fromstring(xml_text)
    except ET.ParseError as exc:
        return ValidationResult(False, None, foreground_package, [f"invalid hierarchy xml: {exc}"])

    detected = find_marker(root, expected_marker)
    if not detected:
        errors.append(f"missing screen marker {expected_marker}")

    joined = "\n".join(collect_visible_text(root))
    for pat in CRASH_PATTERNS:
        if pat.search(joined):
            errors.append(f"crash dialog pattern: {pat.pattern}")

    lower_joined = joined.lower()
    for node in iter_nodes(root):
        pkg = node.attrib.get("package", "")
        if pkg and any(hint in pkg for hint in LAUNCHER_HINTS):
            errors.append(f"launcher UI detected in hierarchy package={pkg}")
            break
    if not any("launcher UI" in e for e in errors):
        if any(hint in lower_joined for hint in LAUNCHER_HINTS):
            errors.append("launcher UI detected in hierarchy")

    if not allow_loading:
        for hint in ERROR_HINTS:
            if hint.lower() in lower_joined:
                errors.append(f"error/loading UI detected: {hint}")

    for hint in STORE_COPY_FORBIDDEN:
        if hint in lower_joined:
            errors.append(f"store screenshot forbidden copy: {hint}")

    for text in collect_visible_text(root):
        if SCREEN_MARKER.match(text):
            continue
        if READINESS_MARKER.match(text):
            continue
        if CONTENT_ROOT_MARKER.match(text):
            continue
        if GEOMETRY_MARKER.match(text):
            continue
        if RAW_KEY.match(text) and not text.startswith("com."):
            errors.append(f"raw localization key visible: {text}")
            break

    return ValidationResult(len(errors) == 0, detected, foreground_package, errors)


def validate_screen_business_rules(
    *,
    screen: str,
    texts: list[str],
    allow_paywall_error_state: bool = False,
) -> list[str]:
    errors: list[str] = []
    joined = "\n".join(texts)
    lower = joined.lower()

    if screen == "dashboard":
        if not re.search(r"\b\d{1,3}\b", joined):
            errors.append("dashboard missing risk score")
        if "aqi" not in lower and "metric_aqi" not in lower:
            if not re.search(r"\b\d{2,3}\b", joined):
                errors.append("dashboard missing AQI/metrics")

    if screen == "planner":
        if "plan ready" in lower and "live" in lower:
            errors.append("planner stale plan ready/live status text")
        if "24" not in joined and "hour" not in lower and "hourly" not in lower:
            errors.append("planner missing 24-hour chart section")
        day_parts = sum(
            1 for token in ("morning", "evening", "night", "утро", "вечер", "ночь", "day")
            if token in lower
        )
        if day_parts < 3:
            errors.append("planner missing day-part cards")

    if screen == "symptoms":
        if "⚠" in joined or "★" in joined or "☆" in joined:
            errors.append("symptoms uses text symbol icons")
        if "12/7" in joined or "12 of 7" in lower:
            errors.append("symptoms impossible progress copy")

    if screen == "insights":
        for match in PROGRESS_OVERFLOW.finditer(joined):
            numerator = int(match.group(1))
            denominator = int(match.group(2))
            if numerator > denominator:
                errors.append(f"insights impossible progress {numerator}/{denominator}")

    if screen == "settings":
        if re.search(r"\b-\b", joined) and "ai_range" in lower:
            errors.append("settings placeholder dash detected")
        connect_cta = any(
            t.strip().lower() in {"connect", "подключить", "conectar", "connetti", "connecter"}
            for t in texts
        )
        disconnect_cta = any(
            (
                t.strip().lower() in {"disconnect", "desconectar", "disconnetti", "déconnecter", "deconnecter"}
                or "отключ" in t.lower()
                or t.strip().lower().startswith("disconnect")
            )
            for t in texts
        )
        if connect_cta and disconnect_cta:
            errors.append("settings shows both Connect and Disconnect")
        if "restore purchases" not in lower and "восстановить покупки" not in lower:
            errors.append("settings missing Restore purchases")
        if "manage subscription" not in lower and "управлять подпиской" not in lower:
            errors.append("settings missing Manage subscription")
        if "hello@hiair.io" not in lower:
            errors.append("settings missing support email")

    if screen == "paywall" and not allow_paywall_error_state:
        for hint in PAYWALL_UNAVAILABLE_HINTS:
            if hint.lower() in lower:
                errors.append(f"paywall catalog unavailable: {hint}")
        if "terms" not in lower and "paywall.terms" not in joined:
            errors.append("paywall missing Terms disclosure")
        if "privacy" not in lower and "paywall.privacy" not in joined:
            errors.append("paywall missing Privacy disclosure")
        if "restore" not in lower:
            errors.append("paywall missing Restore purchases")
        if "close" not in lower and "закрыть" not in lower:
            errors.append("paywall missing Close")

    if screen == "onboarding":
        if "next" not in lower and "onboarding.next" not in joined:
            errors.append("onboarding missing primary CTA")

    if screen == "auth":
        login_tokens = ("log in", "login", "вход")
        register_tokens = ("sign up", "signup", "регистрация")
        login_index = next((i for i, t in enumerate(texts) if t.strip().lower() in login_tokens), -1)
        register_index = next((i for i, t in enumerate(texts) if t.strip().lower() in register_tokens), -1)
        if login_index < 0:
            errors.append("auth missing Login primary CTA")
        if register_index < 0:
            errors.append("auth missing Register CTA")
        if login_index >= 0 and register_index >= 0 and login_index >= register_index:
            errors.append("auth Login must appear above Register")
        if "google" not in lower:
            errors.append("auth missing Google OAuth")
        if "sign in with apple" in lower or "войти через apple" in lower:
            errors.append("auth must not show Sign in with Apple")

    return errors


def validate_hierarchy_with_business_rules(
    xml_text: str,
    *,
    expected_marker: str,
    foreground_package: str | None,
    screen: str,
    allow_loading: bool = False,
    allow_paywall_error_state: bool = False,
) -> ValidationResult:
    base = validate_hierarchy(
        xml_text,
        expected_marker=expected_marker,
        foreground_package=foreground_package,
        allow_loading=allow_loading,
    )
    if not base.ok:
        return base
    try:
        root = ET.fromstring(xml_text)
    except ET.ParseError as exc:
        return ValidationResult(False, base.detected_marker, foreground_package, [f"invalid hierarchy xml: {exc}"])
    business_errors = validate_screen_business_rules(
        screen=screen,
        texts=collect_visible_text(root),
        allow_paywall_error_state=allow_paywall_error_state,
    )
    errors = base.errors + business_errors
    return ValidationResult(len(errors) == 0, base.detected_marker, foreground_package, errors)
