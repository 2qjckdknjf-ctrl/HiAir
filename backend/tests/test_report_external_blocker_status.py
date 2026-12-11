"""Regression cases for daily and strict External Blocker Ops."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts import report_external_blocker_status as status


def reports(ready=False):
    return (
        {"gate": "closure-readiness", "all_ready": ready, "rows": [{
            "issue_number": 4, "readiness": "READY" if ready else "NOT_READY",
            "checkboxes_done": 8 if ready else 4, "checkboxes_total": 8,
        }]},
        {"gate": "evidence-completeness", "all_complete": ready, "rows": [{
            "issue_number": 4, "ext_id": "EXT-003",
            "status": "COMPLETE" if ready else "INCOMPLETE",
            "missing_fields": [] if ready else ["Legal approver"],
        }]},
    )


class ReportExternalBlockerStatusTest(unittest.TestCase):
    def run_report(self, reports_, *args):
        with tempfile.TemporaryDirectory() as workdir:
            summary = Path(workdir) / "summary.md"
            with (
                patch.object(sys, "argv", ["report", "--report-dir", workdir, *args]),
                patch.dict(status.os.environ, {"GITHUB_STEP_SUMMARY": str(summary)}),
                patch.object(status, "load_gate", side_effect=reports_),
            ):
                code = status.main()
            return code, summary.read_text(encoding="utf-8")

    def test_daily_waiting_is_visible_without_an_incident(self):
        code, summary = self.run_report(reports())
        self.assertEqual(code, 0)
        self.assertIn("BLOCKED: waiting for release evidence", summary)

    def test_same_blocker_fails_strict_release(self):
        code, summary = self.run_report(reports(), "--strict")
        self.assertEqual(code, 1)
        self.assertIn("Legal approver", summary)

    def test_complete_prerequisites_pass_both_modes(self):
        for args in ((), ("--strict",)):
            with self.subTest(args=args):
                code, summary = self.run_report(reports(ready=True), *args)
                self.assertEqual(code, 0)
                self.assertIn("External Blocker Ops: READY", summary)

    def test_inconsistent_issue_set_is_an_error(self):
        closure, evidence = reports()
        evidence["rows"] = []
        with self.assertRaisesRegex(ValueError, "same set"):
            self.run_report((closure, evidence))

    def test_stale_report_is_not_reused_when_gate_crashes(self):
        with tempfile.TemporaryDirectory() as workdir:
            report = Path(workdir) / "report.json"
            report.write_text(json.dumps(reports()[0]), encoding="utf-8")
            with patch.object(status.subprocess, "run", return_value=subprocess.CompletedProcess([], 1)):
                with self.assertRaisesRegex(RuntimeError, "no trustworthy report"):
                    status.load_gate("fake.py", report, "closure-readiness", "all_ready")
            self.assertFalse(report.exists())

    def test_malformed_report_with_exit_one_is_a_real_error(self):
        with tempfile.TemporaryDirectory() as workdir:
            report = Path(workdir) / "report.json"

            def malformed(*args, **kwargs):
                report.write_text("invalid json", encoding="utf-8")
                return subprocess.CompletedProcess(args, 1)

            with patch.object(status.subprocess, "run", side_effect=malformed):
                with self.assertRaisesRegex(RuntimeError, "no trustworthy report"):
                    status.load_gate("fake.py", report, "closure-readiness", "all_ready")

    def test_unchanged_run_posts_once_and_next_state_posts_once(self):
        comments = []

        def post(cmd, **kwargs):
            comments.append({"author": {"login": "github-actions"}, "body": cmd[-1]})

        with (
            patch.object(status.subprocess, "check_output", side_effect=lambda *a, **k: json.dumps({
                "comments": comments,
            })),
            patch.object(status.subprocess, "run", side_effect=post),
        ):
            _, summary, digest = status.render(status.build_snapshot(*reports()))
            status.announce("owner/repo", 7, summary, digest)
            status.announce("owner/repo", 7, summary, digest)
            self.assertEqual(len(comments), 1)
            _, new_summary, new_digest = status.render(status.build_snapshot(*reports(ready=True)))
            status.announce("owner/repo", 7, new_summary, new_digest)
            status.announce("owner/repo", 7, new_summary, new_digest)
            self.assertEqual(len(comments), 2)
            status.announce("owner/repo", 7, summary, digest)
            self.assertEqual(len(comments), 3)
