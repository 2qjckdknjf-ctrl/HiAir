# EVIDENCE_INDEX — 2026-12-26

## Live production

- `/api/health` `deploy_git_sha=fab427f6808acbb26c396470a60e319bfee00b4c`
- `/api/health` `app_source_sha256=ff665c920c2e9ec8732d5bd8f6bd79add52f06dba90b215e7bf4597ec213e555`
- Backend Deploy Production `51930928274` PASS
- `post_deploy_api_smoke.py --require-live-ai --expect-sha fab427f6` PASS, `llm_success_count=2`
- Live homepage `https://hiair.io` Version 1.2; `/terms/` and `/privacy/` load
- `smoke_feature_surfaces_prod.py` PASS
- `health_intelligence_production_smoke.py` PASS
- `subscription_production_smoke.py` PASS
- Auth probes: signup/login 410; invalid bearer exactly Invalid Supabase token

## Store / device

- App Store page: HiAir 1.2, `https://apps.apple.com/app/id6773610034`
- ASC build `a059f23f-18a9-4482-add8-3f4b31783eaa` 348 VALID / READY_FOR_BETA_TESTING, train 1.2.1
- Play Internal 1.2.0 (305): run `51931495258`, edit `10351783112002448115`, AAB sha256 `dac345c693839a4fb52c1d788791f22effcc36488bbeefd5341133128544c169`
- Play production re-upload `51931854570` FAILED: version code 305 already used
- Play `com.hiair` HTTP 404
- Owner Console 2026-12-26: Internal 305 active; closed testing 0 opted-in; production access disabled until 12 opted-in testers for 14 consecutive days
- Physical acceptance 348/305: `docs/release/qa/PHYSICAL_ACCEPTANCE_348_305_2026-12-26.md` — NOT RUN
- Physical iPhone `00008150-001E4C911100C01C` unavailable on 2026-12-26; last observation 1.2 (347)
- adb: no device
- Android emulator screenshots: `.evidence/android-screenshots/20261219-phone-en-dec19-paywall-close/` and `.evidence/android-screenshots/20261219-tablet-en-dec19-paywall-close/`
- Physical 347 dashboard observation: `.evidence/dec19-autonomous-2026-12-19/physical-347-observe/dashboard-launch.png`
- Manifest: `docs/release/RELEASE_MANIFEST_305_2026-12-26.json`

## Docs

- `docs/audit/PYTEST_PRODUCTION_DB_ISOLATION_2026-12-19.md`
- `docs/audit/PROD_LEGACY_AUTH_FAIL_CLOSED_2026-12-19.md`
- `docs/release/RELEASE_MANIFEST_348_2026-12-19.json`
- `docs/audit/RESTORE_APPLE_AUTH_ROOT_CAUSE_2026-12-12.md`
- `docs/execution/autonomous/HANDOFF.md`
