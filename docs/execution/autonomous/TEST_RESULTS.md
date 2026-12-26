# TEST_RESULTS — 2026-12-26

## PASS

- PR #156 required CI: backend-smoke, android-build, ios-build; merged `fab427f6`
- Backend Deploy Production run `51930928274` PASS
- `curl https://api.hiair.io/api/health` → `deploy_git_sha=fab427f6`, fingerprint `ff665c92`
- Local digest matches live `app_source_sha256`
- `post_deploy_api_smoke.py --require-live-ai --expect-sha fab427f6…` → **PASS** (`llm_success_count=2`)
- Live `POST /api/air/recompute-risk` returned `explanationSource=llm`
- `smoke_feature_surfaces_prod.py` → **PASS**
- `health_intelligence_production_smoke.py` → **PASS**
- `subscription_production_smoke.py` → **PASS**
- Live auth probes: signup/login **410**; invalid bearer exactly **Invalid Supabase token**
- Live `https://hiair.io` shows Version 1.2; `/terms/` and `/privacy/` load
- ASC: TestFlight 1.2.1 (348) VALID / READY_FOR_BETA_TESTING; App Store 1.2 READY_FOR_SALE
- Android local `:app:testDebugUnitTest` PASS
- iOS local HiAirTests **301 passed, 0 failed/skipped**; runtime gate PASS
- Signed local AAB validate_store_release_builds PASS
- Play Internal upload run `51931495258` SUCCESS for 1.2.0 (305)
- Smoke retry unit tests 22 passed `--no-cov` on 2026-12-26
- `check_external_readiness.py`: MISSING=0, BLOCKED=1 (physical matrix Status BLOCKED; 3 PASS, 30 unresolved)
- Android versionCode guard: isolated patch 10/10; integrated branch 11/11 `--no-cov` (includes current `RELEASE_TRAIN.json` floor 305 → next candidate 306)

## FAIL / BLOCKED

- Play production re-upload run `51931854570` FAILED: Version code 305 has already been used
- Play public storefront — HTTP 404
- Play closed testing — owner Console 2026-12-26: 0 opted-in; production access needs 12 opted-in for 14 consecutive days
- Physical iPhone 2026-12-26 unavailable; last observation 347
- Physical Restore / Action / Insights — HITL
- EXT closure-readiness — 4/8, 4/8, 7/9 NOT_READY
- Dependabot #113/#116/#117/#119/#120 android-build FAIL on current AGP 8.5.2 / Kotlin 1.9.24
- Play Console and App Store Connect browser sessions require owner login

## NOT_RUN

- Physical Android matrix
- Physical acceptance scenario `docs/release/qa/PHYSICAL_ACCEPTANCE_348_305_2026-12-26.md`
- HITL Sandbox restore/purchase on 1.2.1 (348)
- Local full pytest against isolated arm64 Postgres (local Postgres/Docker binaries are x86_64)
- Public App Store 1.2.1 submission
