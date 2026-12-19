# CURRENT_STATE — HiAir autonomous

Updated: 2026-12-19 Europe/Madrid  
Worktree: `/Users/alex/Projects/HIAir-main`  
**production API:** `ba79f514fe1457883fa588d4c807e35163191d06`  
**main:** `ba79f514fe1457883fa588d4c807e35163191d06`  
**TestFlight:** 1.2.1 (348) VALID / READY_FOR_BETA_TESTING  
**device install:** 1.2 (347)

## Verified this session

| Surface | Fact |
|---|---|
| Live App Store | 1.2 (Nov 30) |
| TestFlight 1.2.1 (348) | VALID via Xcode Cloud |
| Production deploy | `backend-deploy-production` 50428527372 PASS |
| Cloudflare API workflow | 50428527325 PASS |
| Auth fail-closed | signup/login 410; invalid token exactly Invalid Supabase token |
| Live AI smoke | PASS `llm_success_count=5` |
| Feature surfaces | PASS on retry after rolling-deploy container restart |
| EXT | 4/8, 4/8, 7/9 |
| Android / Play | none / 404 |

## Active queue

1. Owner install 1.2.1 (348) + HITL Sandbox restore/purchase  
2. EXT / Android / Play remain external  
3. Public App Store submit only after owner verification  
