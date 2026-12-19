from __future__ import annotations

import json
import re
import sys
from datetime import datetime, timedelta
from pathlib import Path
from urllib.parse import urlsplit

try:
    from scripts.gh_cli_retry import run_gh_read
except ImportError:
    from gh_cli_retry import run_gh_read


REPO = "2qjckdknjf-ctrl/HiAir"
FORM_FIELDS = {
    "EXT-003": (
        "Signed legal review artifact URL",
        "Final Privacy Policy URL",
        "Final Terms URL",
        "Legal approver",
    ),
    "EXT-004": (
        "Secret inventory artifact URL",
        "Rotation policy approval artifact URL",
        "Access model approval artifact URL",
        "Security/Ops approver",
    ),
    "EXT-005": (
        "Final screenshot set artifact URL",
        "Final localized copy artifact URL",
        "Privacy/compliance answers artifact URL",
        "Reviewer-notes final copy URL",
    ),
}
UTC_TIMESTAMP = re.compile(r"[0-9]{4}-[0-9]{2}-[0-9]{2}[T ][0-9]{2}:[0-9]{2}(?::[0-9]{2}(?:\.[0-9]{1,6})?)?(?:Z|\+00:00)")
PLACEHOLDER = re.compile(r"\[ADD\]|\[TODO\]|\[TBD\]", re.IGNORECASE)


def _run(cmd: list[str]) -> str:
    return run_gh_read(cmd)


def _list_ext_issues() -> list[dict[str, object]]:
    raw = _run(
        [
            "gh",
            "issue",
            "list",
            "--repo",
            REPO,
            "--label",
            "external-blocker",
            "--json",
            "number,title",
            "--limit",
            "50",
        ]
    )
    issues = json.loads(raw)
    return [i for i in issues if str(i["title"]).startswith("EXT-")]


def _latest_evidence_form_comment(issue_number: int, ext_id: str) -> str | None:
    raw = _run(
        [
            "gh",
            "issue",
            "view",
            str(issue_number),
            "--repo",
            REPO,
            "--json",
            "comments",
        ]
    )
    comments = json.loads(raw).get("comments") or []
    heading = f"Final evidence submission form ({ext_id}):"
    for comment in reversed(comments):
        body = str(comment.get("body", ""))
        # Some original templates were posted with literal escaped LF characters.
        if "\n" not in body and body.strip().startswith(heading + r"\n"):
            body = body.replace(r"\n", "\n")
        first_line = body.strip().partition("\n")[0].strip()
        if first_line == heading:
            return body
    return None


def _incomplete_fields(form: str, ext_id: str) -> list[str]:
    """Validate form structure, not the existence or approval of artifacts."""
    fields = (*FORM_FIELDS[ext_id], "Timestamp (UTC)")
    values: dict[str, list[str]] = {field: [] for field in fields}
    for line in form.strip().splitlines()[1:]:
        line = line.strip()
        if not line.startswith("- "):
            continue
        label, separator, value = line[2:].partition(":")
        if separator and label in values:
            values[label].append(value.strip())

    incomplete: list[str] = []
    for field, entries in values.items():
        if len(entries) != 1 or not entries[0] or PLACEHOLDER.search(entries[0]):
            incomplete.append(field)
            continue
        if entries[0].casefold() in {"add", "todo", "tbd", "pending", "n/a", "none", "-"}:
            incomplete.append(field)
            continue
        if field == "Timestamp (UTC)":
            value = entries[0]
            try:
                valid_time = UTC_TIMESTAMP.fullmatch(value) and datetime.fromisoformat(
                    value.replace("Z", "+00:00")
                ).utcoffset() == timedelta(0)
            except ValueError:
                valid_time = False
            if not valid_time:
                incomplete.append(field)
        if field.endswith(" URL"):
            try:
                url = urlsplit(entries[0])
                valid_link = url.scheme in {"http", "https"} and url.hostname
            except ValueError:
                valid_link = False
            if not valid_link or any(c.isspace() for c in entries[0]):
                incomplete.append(field)
    return incomplete


def _write_json_report(path: Path, rows: list[dict[str, object]], all_complete: bool) -> None:
    report = {
        "gate": "evidence-completeness",
        "all_complete": all_complete,
        "rows": rows,
    }
    path.write_text(json.dumps(report, ensure_ascii=True, indent=2), encoding="utf-8")


def main() -> int:
    json_output: Path | None = None
    if "--json-output" in sys.argv:
        idx = sys.argv.index("--json-output")
        try:
            json_output = Path(sys.argv[idx + 1])
        except IndexError:
            raise SystemExit("--json-output requires a file path")
    issues = sorted(_list_ext_issues(), key=lambda i: int(i["number"]))
    print("External blocker evidence completeness")
    all_complete = True
    rows: list[dict[str, object]] = []
    for issue in issues:
        number = int(issue["number"])
        ext_id = str(issue["title"]).split(":", 1)[0]
        if ext_id not in FORM_FIELDS:
            print(f"- #{number} {ext_id}: UNSUPPORTED_FORM")
            all_complete = False
            rows.append({"issue_number": number, "ext_id": ext_id, "status": "UNSUPPORTED_FORM"})
            continue
        form = _latest_evidence_form_comment(number, ext_id)
        if form is None:
            print(f"- #{number} {ext_id}: MISSING_FORM")
            all_complete = False
            rows.append(
                {
                    "issue_number": number,
                    "ext_id": ext_id,
                    "status": "MISSING_FORM",
                }
            )
            continue
        missing = _incomplete_fields(form, ext_id)
        if missing:
            print(f"- #{number} {ext_id}: INCOMPLETE ({', '.join(missing)})")
            all_complete = False
            rows.append(
                {
                    "issue_number": number,
                    "ext_id": ext_id,
                    "status": "INCOMPLETE",
                    "missing_fields": missing,
                }
            )
        else:
            print(f"- #{number} {ext_id}: COMPLETE")
            rows.append(
                {
                    "issue_number": number,
                    "ext_id": ext_id,
                    "status": "COMPLETE",
                }
            )
    if json_output is not None:
        _write_json_report(json_output, rows, all_complete)
    if not all_complete:
        print("Evidence package is incomplete for at least one external blocker.")
        return 1
    print("All external blocker evidence packages are complete.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
