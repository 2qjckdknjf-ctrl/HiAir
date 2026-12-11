"""Report genuine evidence blockers separately from monitoring failures."""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path

SCRIPTS = Path(__file__).resolve().parent
MARKER = re.compile(r"<!-- hiair-external-blocker-status:v1 ([0-9a-f]{64}) -->")
EVIDENCE_STATES = {"COMPLETE", "INCOMPLETE", "MISSING_FORM", "UNSUPPORTED_FORM"}


def load_gate(script: str, report: Path, gate: str, verdict: str) -> dict:
    report.unlink(missing_ok=True)
    result = subprocess.run(
        [sys.executable, str(SCRIPTS / script), "--json-output", str(report)], check=False
    )
    try:
        data = json.loads(report.read_text(encoding="utf-8"))
        if data["gate"] != gate or type(data[verdict]) is not bool or not isinstance(data["rows"], list):
            raise ValueError(f"{gate}: invalid report contract")
        if result.returncode != (0 if data[verdict] else 1):
            raise ValueError(f"{gate}: report disagrees with command exit {result.returncode}")
    except (OSError, KeyError, TypeError, ValueError) as error:
        raise RuntimeError(f"{gate}: no trustworthy report (exit {result.returncode}): {error}") from error
    return data


def build_snapshot(closure: dict, evidence: dict) -> list[dict]:
    def indexed(rows: list[dict]) -> dict:
        if any(type(r["issue_number"]) is not int or r["issue_number"] < 1 for r in rows):
            raise ValueError("Invalid issue number in blocker report")
        index = {r["issue_number"]: r for r in rows}
        if len(index) != len(rows):
            raise ValueError("Duplicate issue number in blocker report")
        return index

    c, e = indexed(closure["rows"]), indexed(evidence["rows"])
    if c.keys() != e.keys():
        raise ValueError("The gate reports do not cover the same set of open issues")
    snapshot = []
    for n in sorted(c):
        done, total = c[n]["checkboxes_done"], c[n]["checkboxes_total"]
        status, ext = e[n]["status"], e[n]["ext_id"]
        fields = e[n].get("missing_fields", [])
        if (
            type(done) is not int or type(total) is not int or not 0 <= done <= total
            or status not in EVIDENCE_STATES or not re.fullmatch(r"EXT-[0-9]+", ext)
            or not isinstance(fields, list) or not all(isinstance(f, str) for f in fields)
        ):
            raise ValueError(f"Invalid report row for issue #{n}")
        ready = total > 0 and done == total
        if c[n]["readiness"] != ("READY" if ready else "NOT_READY"):
            raise ValueError(f"Inconsistent readiness row for issue #{n}")
        snapshot.append({
            "issue": n, "ext": ext, "done": done, "total": total,
            "ready": ready, "evidence": status, "missing_fields": sorted(fields),
        })
    if closure["all_ready"] != all(row["ready"] for row in snapshot) or evidence["all_complete"] != all(
        row["evidence"] == "COMPLETE" for row in snapshot
    ):
        raise ValueError("Blocker report verdict does not match issue rows")
    return snapshot


def render(snapshot: list[dict]) -> tuple[bool, str, str]:
    ready = all(row["ready"] and row["evidence"] == "COMPLETE" for row in snapshot)
    verdict = "READY" if ready else "BLOCKED: waiting for release evidence"
    lines = [f"### External Blocker Ops: {verdict}"]
    for row in snapshot:
        fields = f" ({', '.join(row['missing_fields'])})" if row["missing_fields"] else ""
        lines.append(
            f"- #{row['issue']} {row['ext']}: {row['done']}/{row['total']} checklist; "
            f"{row['evidence']}{fields}"
        )
    if not snapshot:
        lines.append("- No open blocker issues.")
    digest = hashlib.sha256(json.dumps(snapshot, sort_keys=True).encode()).hexdigest()
    return ready, "\n".join(lines) + "\n", digest


def announce(repo: str, issue: int, summary: str, digest: str) -> None:
    result = subprocess.check_output(
        ["gh", "issue", "view", str(issue), "--repo", repo, "--json", "comments"], text=True
    )
    for comment in reversed(json.loads(result)["comments"]):
        author = (comment.get("author") or {}).get("login")
        if author not in {"github-actions", "github-actions[bot]"}:
            continue
        marker = MARKER.search(comment.get("body") or "")
        if marker:
            if marker.group(1) == digest:
                print("Blocker status unchanged; no duplicate coordination comment.")
                return
            break
    subprocess.run(
        ["gh", "issue", "comment", str(issue), "--repo", repo, "--body",
         f"{summary}\n<!-- hiair-external-blocker-status:v1 {digest} -->"],
        check=True,
    )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--report-dir", type=Path, required=True)
    parser.add_argument("--strict", action="store_true")
    parser.add_argument("--coordinate", nargs=2, metavar=("REPO", "ISSUE"))
    args = parser.parse_args()
    args.report_dir.mkdir(parents=True, exist_ok=True)
    closure = load_gate(
        "check_external_blocker_closure_readiness.py",
        args.report_dir / "closure.json", "closure-readiness", "all_ready",
    )
    evidence = load_gate(
        "check_external_blocker_evidence_completeness.py",
        args.report_dir / "evidence.json", "evidence-completeness", "all_complete",
    )
    ready, summary, digest = render(build_snapshot(closure, evidence))
    print(summary, end="")
    if summary_path := os.environ.get("GITHUB_STEP_SUMMARY"):
        with Path(summary_path).open("a", encoding="utf-8") as file:
            file.write(summary)
    if args.coordinate:
        repo, issue = args.coordinate
        announce(repo, int(issue), summary, digest)
    return int(args.strict and not ready)


if __name__ == "__main__":
    raise SystemExit(main())
