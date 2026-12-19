# TEST_RESULTS — 2026-12-19

## PASS

- PR #141 Backend CI: coverage 78.95%, gate PASS
- Backend Deploy Production run `50426926138` PASS
- `curl https://api.hiair.io/api/health` → `deploy_git_sha=66c2a5be`
- `post_deploy_api_smoke.py --require-live-ai --expect-sha 66c2a5be` → **PASS** (`llm_success_count=4`)
- `smoke_feature_surfaces_prod.py` → **PASS**
- Live auth probes: signup/login **410**; invalid bearer **401** still leaks decoder internals on `66c2a5be`
- Local unit: supabase auth integration, deploy policy, smoke retry

## FAIL / BLOCKED

- Physical Restore / Action / Insights — HITL; device still 347
- EXT closure-readiness — 4/8, 4/8, 7/9 NOT_READY
- Play public storefront — HTTP 404
- `hiair-api-cloudflare` run `50426926121` FAIL: Apple Sign in secrets not mapped (production deploy path still PASS)

## NOT_RUN

- Physical Android matrix
- HITL Sandbox restore/purchase on 1.2.1 (348)
