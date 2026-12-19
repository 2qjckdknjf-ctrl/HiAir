# TEST_RESULTS — 2026-12-19

## PASS

- PR #142 required CI: backend-smoke, android-build, ios-build
- `hiair-api-cloudflare` run `50428527325` PASS
- Backend Deploy Production run `50428527372` PASS
- `curl https://api.hiair.io/api/health` → `deploy_git_sha=ba79f514`, fingerprint `ab26f74f`
- Local digest matches live `app_source_sha256`
- `post_deploy_api_smoke.py --require-live-ai --expect-sha ba79f514…` → **PASS** (`llm_success_count=5`)
- `smoke_feature_surfaces_prod.py` retry → **PASS**
- Live auth probes: signup/login **410**; invalid bearer exactly **Invalid Supabase token**
- Local unit: supabase auth integration, deploy policy, smoke retry

## FAIL / BLOCKED

- First feature-surface smoke during rolling deploy: day-plan 500 `container is not running`; retry PASS
- Physical Restore / Action / Insights — HITL; device still 347
- EXT closure-readiness — 4/8, 4/8, 7/9 NOT_READY
- Play public storefront — HTTP 404

## NOT_RUN

- Physical Android matrix
- HITL Sandbox restore/purchase on 1.2.1 (348)
