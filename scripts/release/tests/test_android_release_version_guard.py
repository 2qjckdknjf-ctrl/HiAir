import importlib.util
import json
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[3]
SPEC = importlib.util.spec_from_file_location(
    "version_guard",
    ROOT / "scripts/release/resolve_android_release_metadata.py",
)
guard = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(guard)


class VersionGuardTests(unittest.TestCase):
    def setUp(self):
        self.train = {
            "android_version_name": "1.2.0",
            "android_version_code": 305,
            "android_last_confirmed_used_version_code": 305,
            "android_next_upload_candidate": None,
        }
        self.env = {
            "PUBLISH_READY": "true",
            "INPUT_PLAY_HIGHEST_VERSION_CODE": "305",
        }

    def test_used_code_is_refused(self):
        with self.assertRaisesRegex(ValueError, "not newer"):
            guard.resolve(self.train, {**self.env, "INPUT_VERSION_CODE": "305"})

    def test_missing_inventory_does_not_name_a_candidate(self):
        with self.assertRaisesRegex(ValueError, "Fresh Play inventory"):
            guard.resolve(
                self.train,
                {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": ""},
            )
        with self.assertRaisesRegex(ValueError, "Fresh Play inventory"):
            guard.resolve(
                self.train,
                {
                    **self.env,
                    "PUBLISH_READY": "false",
                    "INPUT_PLAY_HIGHEST_VERSION_CODE": "",
                },
            )

    def test_next_candidate_is_inventory_plus_one(self):
        highest = 305
        values = guard.resolve(
            self.train,
            {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": str(highest)},
        )
        self.assertEqual(values["version_code"], highest + 1)

    def test_newer_inventory_has_priority_over_confirmed_floor(self):
        highest = 412
        values = guard.resolve(
            self.train,
            {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": str(highest)},
        )
        self.assertEqual(values["version_code"], highest + 1)

    def test_owner_reported_higher_inventory_is_not_hardcoded(self):
        highest = 307
        values = guard.resolve(
            self.train,
            {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": str(highest)},
        )
        self.assertEqual(values["version_code"], highest + 1)
        self.assertNotEqual(values["version_code"], 306)

    def test_stale_inventory_blocks_upload(self):
        with self.assertRaisesRegex(ValueError, "stale"):
            guard.resolve(
                self.train,
                {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": "304"},
            )

    def test_explicit_newer_preserves_track_and_status(self):
        values = guard.resolve(
            self.train,
            {
                **self.env,
                "INPUT_VERSION_CODE": "309",
                "INPUT_TRACK": "beta",
                "INPUT_STATUS": "draft",
            },
        )
        self.assertEqual(
            values,
            {
                "version_name": "1.2.0",
                "version_code": 309,
                "track": "beta",
                "status": "draft",
            },
        )

    def test_limit_has_no_automatic_wrap(self):
        with self.assertRaisesRegex(ValueError, "No versionCode"):
            guard.resolve(
                self.train,
                {
                    **self.env,
                    "INPUT_PLAY_HIGHEST_VERSION_CODE": str(guard.MAX_CODE),
                },
            )

    def test_invalid_floors_and_gates(self):
        for value in ("-1", "3.5", "x", "2100000001"):
            with self.subTest(value=value), self.assertRaises(ValueError):
                guard.resolve(
                    self.train,
                    {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": value},
                )
        with self.assertRaisesRegex(ValueError, "publish readiness"):
            guard.resolve(self.train, {**self.env, "PUBLISH_READY": ""})

    def test_unknown_track_or_version_rejected(self):
        for patch in (
            {"INPUT_TRACK": "wrong"},
            {"INPUT_STATUS": "wrong"},
            {"INPUT_VERSION_NAME": "bad name"},
            {"INPUT_VERSION_CODE": "2100000001"},
        ):
            with self.subTest(patch=patch), self.assertRaises(ValueError):
                guard.resolve(self.train, {**self.env, **patch})

    def test_release_train_does_not_name_next_candidate(self):
        train = json.loads((ROOT / "docs/release/RELEASE_TRAIN.json").read_text())
        self.assertEqual(train["android_last_confirmed_used_version_code"], 305)
        self.assertIsNone(train["android_independent_highest_used_version_code"])
        self.assertIsNone(train["android_next_upload_candidate"])
        source = (ROOT / "scripts/release/resolve_android_release_metadata.py").read_text()
        self.assertNotIn("306", source)

    def test_tag_trigger_is_retired_and_cannot_name_a_candidate(self):
        workflow = (ROOT / ".github/workflows/android-release.yml").read_text()
        self.assertNotIn("\n  push:\n", workflow)
        self.assertNotIn("\n    tags:\n", workflow)
        self.assertIn("workflow_dispatch:", workflow)
        self.assertIn("required: true", workflow)
        with self.assertRaisesRegex(ValueError, "retired"):
            guard.prepare_execution_inventory(
                {
                    **self.env,
                    "GITHUB_EVENT_NAME": "push",
                    "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON": "",
                }
            )
        with self.assertRaisesRegex(ValueError, "Fresh Play inventory"):
            guard.resolve(
                self.train,
                {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": ""},
            )

    def test_queued_stale_dispatch_inventory_fails_closed(self):
        dispatch_snapshot = "305"
        live_after_prior_upload = 307

        def fake_live(_credentials, _package="com.hiair"):
            return live_after_prior_upload

        with self.assertRaisesRegex(ValueError, "stale"):
            guard.prepare_execution_inventory(
                {
                    **self.env,
                    "GITHUB_EVENT_NAME": "workflow_dispatch",
                    "INPUT_PLAY_HIGHEST_VERSION_CODE": dispatch_snapshot,
                    "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON": '{"client_email":"a@b.c","private_key":"k"}',
                },
                fetch_live=fake_live,
            )

    def test_execution_inventory_must_match_fresh_dispatch_snapshot(self):
        def fake_live(_credentials, _package="com.hiair"):
            return 305

        prepared = guard.prepare_execution_inventory(
            {
                **self.env,
                "GITHUB_EVENT_NAME": "workflow_dispatch",
                "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON": '{"client_email":"a@b.c","private_key":"k"}',
            },
            fetch_live=fake_live,
        )
        values = guard.resolve(self.train, prepared)
        self.assertEqual(values["version_code"], 305 + 1)
        self.assertEqual(prepared["LIVE_PLAY_HIGHEST_VERSION_CODE"], "305")

    def test_live_inventory_refresh_failure_fails_closed(self):
        def boom(_credentials, _package="com.hiair"):
            raise ValueError("Play inventory request failed")

        with self.assertRaisesRegex(ValueError, "Play inventory request failed"):
            guard.prepare_execution_inventory(
                {
                    **self.env,
                    "GITHUB_EVENT_NAME": "workflow_dispatch",
                    "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON": '{"client_email":"a@b.c","private_key":"k"}',
                },
                fetch_live=boom,
            )

    def test_publish_ready_requires_execution_refresh_credentials(self):
        with self.assertRaisesRegex(ValueError, "refresh inventory at execution"):
            guard.prepare_execution_inventory(
                {
                    **self.env,
                    "GITHUB_EVENT_NAME": "workflow_dispatch",
                    "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON": "",
                }
            )

    def test_workflow_refreshes_inventory_at_execution_under_serialization(self):
        workflow = (ROOT / ".github/workflows/android-release.yml").read_text()
        self.assertIn("concurrency:", workflow)
        self.assertIn("cancel-in-progress: false", workflow)
        self.assertIn("GITHUB_EVENT_NAME: ${{ github.event_name }}", workflow)
        self.assertIn(
            "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON: ${{ secrets.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON }}",
            workflow,
        )
        self.assertIn("PLAY_PACKAGE_NAME: com.hiair", workflow)
        self.assertIn("play_highest_used_version_code:", workflow)

    def test_fetch_play_highest_used_reads_bundles_apks_and_tracks(self):
        responses = {
            "edit": {"id": "edit-1"},
            "bundles": {"bundles": [{"versionCode": 305}, {"versionCode": 307}]},
            "apks": {"apks": [{"versionCode": 302}]},
            "tracks": {
                "tracks": [
                    {"releases": [{"versionCodes": ["305"]}]},
                ]
            },
        }

        def fake_http(url, **kwargs):
            if url.endswith("/edits") and kwargs.get("method") == "POST":
                return responses["edit"]
            if url.endswith("/bundles"):
                return responses["bundles"]
            if url.endswith("/apks"):
                return responses["apks"]
            if url.endswith("/tracks"):
                return responses["tracks"]
            if kwargs.get("method") == "DELETE":
                return {}
            raise AssertionError(url)

        with patch.object(guard, "play_access_token", return_value="token"), patch.object(
            guard, "_http_json", side_effect=fake_http
        ):
            highest = guard.fetch_play_highest_used(
                '{"client_email":"a@b.c","private_key":"k"}'
            )
        self.assertEqual(highest, 307)
        with self.assertRaisesRegex(ValueError, "not allowed"):
            guard.fetch_play_highest_used(
                '{"client_email":"a@b.c","private_key":"k"}',
                "com.other.app",
            )
        with self.assertRaisesRegex(ValueError, "refused"):
            guard._http_json("https://example.invalid/token")


if __name__ == "__main__":
    unittest.main()
