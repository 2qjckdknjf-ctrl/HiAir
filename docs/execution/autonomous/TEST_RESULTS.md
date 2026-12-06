# TEST_RESULTS — 2026-12-05 (post-deploy)

## PASS

- PR #125 required CI: backend-smoke, android-build, ios-build
- Backend Deploy Production run `47533377874` — all jobs PASS
- `curl https://api.hiair.io/api/health` → `deploy_git_sha=282744e3`
- `post_deploy_api_smoke.py --require-live-ai` → **PASS** (`llm_success_count=7`) — evidence `26b-post-deploy-smoke-authed.txt`
- Earlier: locale/PRED/dependabot pytest PASS; physical dashboard 2/2 + catalog PASS

## FAIL / BLOCKED

- Physical Restore / Action / Insights — still not PASS; XCTest often waits on device lock
- EXT closure-readiness — 4/8, 4/8, 7/9 NOT_READY
- Play public storefront — HTTP 404

## NOT_RUN

- Full backend coverage gate on this host after merge
- Physical Android matrix
