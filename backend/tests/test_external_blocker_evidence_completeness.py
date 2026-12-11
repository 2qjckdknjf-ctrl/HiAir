"""Regression coverage for the External Blocker Ops evidence gate."""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts import check_external_blocker_evidence_completeness as evidence


HEADER = "Final evidence submission form (EXT-003):"
COMPLETE = "\n".join(
    (
        HEADER,
        "",
        "- Signed legal review artifact URL: https://example.test/legal-review",
        "- Final Privacy Policy URL: https://example.test/privacy",
        "- Final Terms URL: https://example.test/terms",
        "- Legal approver: Test approver",
        "- Timestamp (UTC): 2026-12-08T19:00:00Z",
    )
)
PROGRESS = (
    "## Evidence inventory (no signature claimed)\n\n"
    "- Final evidence submission form with real artifacts still required"
)


class EvidenceGateTest(unittest.TestCase):
    def assert_gate(self, comments, expected_status, ext_id="EXT-003"):
        issues = [{"number": 4, "title": f"{ext_id}: Legal signoff"}]
        with tempfile.TemporaryDirectory() as workdir:
            target = Path(workdir) / "evidence.json"
            with (
                patch.object(sys, "argv", ["checker", "--json-output", str(target)]),
                patch.object(
                    evidence,
                    "_run",
                    side_effect=[
                        json.dumps(issues),
                        json.dumps({"comments": [{"body": body} for body in comments]}),
                    ],
                ),
            ):
                code = evidence.main()
            report = json.loads(target.read_text(encoding="utf-8"))
        self.assertEqual(report["rows"][0]["status"], expected_status)
        self.assertEqual(report["all_complete"], expected_status == "COMPLETE")
        self.assertEqual(code, 0 if expected_status == "COMPLETE" else 1)

    def test_progress_does_not_replace_placeholder_form(self):
        template = COMPLETE.replace("Test approver", "[ADD]")
        self.assert_gate([template, PROGRESS], "INCOMPLETE")

    def test_legacy_template_with_literal_escaped_line_breaks(self):
        template = COMPLETE.replace("Test approver", "[ADD]").replace("\n", r"\n")
        self.assert_gate([template, PROGRESS], "INCOMPLETE")

    def test_prose_without_form_is_missing(self):
        self.assert_gate([PROGRESS], "MISSING_FORM")

    def test_progress_does_not_replace_completed_form(self):
        self.assert_gate([COMPLETE, PROGRESS], "COMPLETE")

    def test_complete_replacement_form_is_accepted(self):
        self.assert_gate([HEADER, COMPLETE], "COMPLETE")

    def test_latest_incomplete_form_cannot_fall_back_to_old_complete_form(self):
        self.assert_gate([COMPLETE, HEADER], "INCOMPLETE")

    def test_form_for_different_blocker_is_not_accepted(self):
        self.assert_gate([COMPLETE.replace("EXT-003", "EXT-004")], "MISSING_FORM")

    def test_blank_or_missing_required_fields(self):
        for body in (
            COMPLETE.replace("Test approver", "   "),
            COMPLETE.split("\n- Timestamp")[0],
        ):
            with self.subTest(body=body):
                self.assert_gate([body], "INCOMPLETE")

    def test_duplicate_and_non_url_fields(self):
        for body in (
            COMPLETE + "\n- Legal approver: Another approver",
            COMPLETE.replace("https://example.test/privacy", "not a link"),
        ):
            with self.subTest(body=body):
                self.assert_gate([body], "INCOMPLETE")

    def test_timestamp_must_be_a_real_utc_time(self):
        for value in ("2026-02-30T12:00:00Z", "2026-12-08T19:00:00", "2026-12-08T20:00:00+01:00"):
            with self.subTest(value=value):
                self.assert_gate([COMPLETE.replace("2026-12-08T19:00:00Z", value)], "INCOMPLETE")

    def test_utc_timestamp_accepts_zero_offset(self):
        self.assert_gate([COMPLETE.replace("19:00:00Z", "19:00:00+00:00")], "COMPLETE")

    def test_unknown_blocker_fails_closed(self):
        self.assert_gate([COMPLETE], "UNSUPPORTED_FORM", "EXT-999")
