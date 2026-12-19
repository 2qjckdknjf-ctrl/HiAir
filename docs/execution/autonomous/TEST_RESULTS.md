# TEST_RESULTS — 2026-12-19

## PASS

- PR #145 required CI: backend-smoke, android-build, ios-build
- Backend Deploy Production run `50438222607` PASS
- `curl https://api.hiair.io/api/health` → `deploy_git_sha=96d31a89`, fingerprint `ab26f74f`
- Local digest matches live `app_source_sha256`
- `post_deploy_api_smoke.py --require-live-ai --expect-sha 96d31a89…` → **PASS** (`llm_success_count=10`)
- `smoke_feature_surfaces_prod.py` → **PASS**
- Live auth probes: signup/login **410**; invalid bearer exactly **Invalid Supabase token**
- Local unit: supabase auth integration, deploy policy, smoke retry (`--no-cov`)
- ASC: TestFlight 1.2.1 (348) VALID / READY_FOR_BETA_TESTING; App Store 1.2 READY_FOR_SALE
- IAP products monthly/yearly APPROVED

## FAIL / BLOCKED

- Physical Restore / Action / Insights — HITL; device still 347
- EXT closure-readiness — 4/8, 4/8, 7/9 NOT_READY
- Play public storefront — HTTP 404
- Dependabot #113/#116/#117/#119/#120 android-build FAIL on current AGP 8.5.2 / Kotlin 1.9.24
- `hiair-api-cloudflare` `50433066487` CANCELLED (concurrency with production deploy)

## NOT_RUN

- Physical Android matrix
- HITL Sandbox restore/purchase on 1.2.1 (348)
