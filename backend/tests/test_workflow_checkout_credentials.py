"""GitHub Actions checkouts must not persist the job token on disk."""

from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
WORKFLOWS = ROOT / ".github" / "workflows"


def test_all_workflow_checkouts_disable_persist_credentials() -> None:
    missing: list[str] = []
    for path in sorted(WORKFLOWS.glob("*.yml")):
        lines = path.read_text(encoding="utf-8").splitlines()
        for index, line in enumerate(lines):
            if "uses: actions/checkout@" not in line:
                continue
            window = "\n".join(lines[index : index + 6])
            if "persist-credentials: false" not in window:
                missing.append(f"{path.name}:{index + 1}")
    assert missing == []
