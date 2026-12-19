# CURRENT_STATE — HiAir autonomous

Updated: 2026-12-19 Europe/Madrid  
Worktree: `/Users/alex/Projects/HIAir-main`  
**production API:** `66c2a5bee0b68491f9a6b3a65284699b4ef49294`  
**main:** `66c2a5bee0b68491f9a6b3a65284699b4ef49294`  
**TestFlight:** 1.2.1 (348) VALID / READY_FOR_BETA_TESTING  
**device install:** 1.2 (347)

## Verified this session

| Surface | Fact |
|---|---|
| Live App Store | 1.2 READY_FOR_SALE (2026-11-30) |
| TestFlight 1.2.1 (348) | VALID via Xcode Cloud |
| Production deploy | `backend-deploy-production` 50426926138 PASS |
| Auth fail-closed | signup/login 410; invalid token 401 with decoder leak until follow-up deploy |
| Apple Sign In container env | Worker secrets synced; CONTAINER_ENV_KEYS forwarding pending follow-up |
| Live AI smoke | PASS `llm_success_count=4` |
| Feature surfaces | PASS |
| External readiness | MISSING=0, BLOCKED=1 |
| EXT | 4/8, 4/8, 7/9 |
| Android / Play | none / 404 |

## Active queue

1. Owner install 1.2.1 (348) + HITL Sandbox restore/purchase  
2. EXT / Android / Play remain external  
3. Public App Store submit only after owner verification  
