import importlib.util
import json
import unittest
from pathlib import Path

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


if __name__ == "__main__":
    unittest.main()
