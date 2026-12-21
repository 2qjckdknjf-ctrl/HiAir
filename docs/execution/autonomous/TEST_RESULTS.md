# TEST_RESULTS — 2026-12-21

## PASS

- PR #147 required CI: backend-smoke (coverage 78.99%), android-build, ios-build
- Backend Deploy Production run `50440914772` PASS
- PR #153 required CI PASS; Backend Deploy Production `50462945280` PASS
- `curl https://api.hiair.io/api/health` → `deploy_git_sha=b286ffa1`, fingerprint `ff665c92`
- Local digest matches live `app_source_sha256`
- `post_deploy_api_smoke.py --require-live-ai --expect-sha b286ffa1…` → **PASS** (`llm_success_count=14`)
- `smoke_feature_surfaces_prod.py` → **PASS**
- Live auth probes: signup/login **410**; invalid bearer exactly **Invalid Supabase token**
- Live `https://hiair.io` shows Version 1.2; `/terms/` and `/privacy/` load
- Local unit: pytest DB isolation + deploy SHA PATH (`--no-cov`) 9 passed
- Local DB test without isolated Postgres now fails on localhost:5432, not production FKs
- Local `run_backend_gate.py` refuses pooler host from `.env.local`
- ASC: TestFlight 1.2.1 (348) VALID / READY_FOR_BETA_TESTING; App Store 1.2 READY_FOR_SALE
- Android unit `FirstRunOnboardingRendererTest` PASS; capture validator 13 passed; debug assemble PASS
- Android emulator store capture 9/9 PASS on `hiair-qa-phone` and `hiair-qa-tablet`, including Auth and paywall Close
- Local unit: GitHub CLI retry + EXT evidence gate (`--no-cov`) PASS
- Physical 347 unlocked dashboard observation: live RU risk 20 / Низкий; not full matrix PASS
- `check_external_readiness.py`: MISSING=0, BLOCKED=1 (physical matrix Status BLOCKED; 3 PASS, 30 unresolved)
- 2026-12-21 live recheck: `/api/health` still `b286ffa1` / `ff665c92`; signup/login 410; invalid bearer exactly Invalid Supabase token; iTunes App Store 1.2; Play 404; terms/privacy/home 200; EXT 4/8, 4/8, 7/9 INCOMPLETE

## FAIL / BLOCKED

- Earlier local full pytest FAILED 6 tests because `.env.local` pointed at production; leftover `@example.test` users 0; no migrations applied 2026-12-19
- Physical Restore / Action / Insights — HITL; device still 347
- EXT closure-readiness — 4/8, 4/8, 7/9 NOT_READY
- Play public storefront — HTTP 404
- Dependabot #113/#116/#117/#119/#120 android-build FAIL on current AGP 8.5.2 / Kotlin 1.9.24

## NOT_RUN

- Physical Android matrix
- HITL Sandbox restore/purchase on 1.2.1 (348)
- Local full pytest against isolated arm64 Postgres (local Postgres/Docker binaries are x86_64)
