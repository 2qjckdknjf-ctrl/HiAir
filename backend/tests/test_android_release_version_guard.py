import importlib.util
import json
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location("version_guard", Path(__file__).resolve().parents[2] / "scripts/release/resolve_android_release_metadata.py")
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)


class VersionGuardTests(unittest.TestCase):
    def setUp(self):
        self.train = {"android_version_name": "1.2.0", "android_version_code": 305,
                      "android_last_confirmed_used_version_code": 305}
        self.env = {"GITHUB_RUN_NUMBER": "77", "PUBLISH_READY": "true",
                    "INPUT_PLAY_HIGHEST_VERSION_CODE": "305"}

    def test_exact_failed_release_refuses_used_code(self):
        with self.assertRaisesRegex(ValueError, "not newer"):
            guard.resolve(self.train, {**self.env, "INPUT_VERSION_CODE": "305"})

    def test_default_candidate_above_verified_floor(self):
        self.assertEqual(guard.resolve(self.train, self.env)["version_code"], 306)

    def test_newer_inventory_has_priority(self):
        self.assertEqual(guard.resolve(self.train, {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": "412"})["version_code"], 413)

    def test_missing_inventory_blocks_upload(self):
        with self.assertRaisesRegex(ValueError, "Before uploading"):
            guard.resolve(self.train, {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": ""})

    def test_stale_inventory_blocks_upload(self):
        with self.assertRaisesRegex(ValueError, "stale"):
            guard.resolve(self.train, {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": "304"})

    def test_build_only_does_not_require_inventory(self):
        self.assertEqual(guard.resolve(self.train, {**self.env, "PUBLISH_READY": "false", "INPUT_PLAY_HIGHEST_VERSION_CODE": ""})["version_code"], 306)

    def test_explicit_newer_preserves_track_and_status(self):
        values = guard.resolve(self.train, {**self.env, "INPUT_VERSION_CODE": "309", "INPUT_TRACK": "beta", "INPUT_STATUS": "draft"})
        self.assertEqual(values, {"version_name": "1.2.0", "version_code": 309, "track": "beta", "status": "draft"})

    def test_limit_has_no_automatic_wrap(self):
        with self.assertRaisesRegex(ValueError, "No versionCode"):
            guard.resolve(self.train, {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": str(guard.MAX_CODE)})

    def test_invalid_floors_and_gates(self):
        for value in ("-1", "3.5", "x", "2100000001"):
            with self.subTest(value=value), self.assertRaises(ValueError):
                guard.resolve(self.train, {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": value})
        with self.assertRaisesRegex(ValueError, "publish readiness"):
            guard.resolve(self.train, {**self.env, "PUBLISH_READY": ""})

    def test_unknown_track_or_version_rejected(self):
        for patch in ({"INPUT_TRACK": "wrong"}, {"INPUT_STATUS": "wrong"}, {"INPUT_VERSION_NAME": "bad name"}, {"INPUT_VERSION_CODE": "2100000001"}):
            with self.subTest(patch=patch), self.assertRaises(ValueError):
                guard.resolve(self.train, {**self.env, **patch})

    def test_release_train_records_used_305_floor(self):
        train = json.loads(
            (Path(__file__).resolve().parents[2] / "docs/release/RELEASE_TRAIN.json").read_text()
        )
        self.assertEqual(train["android_last_confirmed_used_version_code"], 305)
        self.assertEqual(
            guard.resolve(train, {**self.env, "INPUT_PLAY_HIGHEST_VERSION_CODE": "305"})["version_code"],
            306,
        )
