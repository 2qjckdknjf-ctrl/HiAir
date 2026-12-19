# CURRENT_STATE — HiAir autonomous

Updated: 2026-12-19 Europe/Madrid  
Worktree: `/Users/alex/Projects/HIAir-main`  
**production API:** `0be5fc9b590688d6da8a9c487fabf7150f0058bd`  
**main:** `0be5fc9b590688d6da8a9c487fabf7150f0058bd`  
**TestFlight:** 1.2.1 (348) VALID / READY_FOR_BETA_TESTING  
**device install:** 1.2 (347)

## Verified this session

| Surface | Fact |
|---|---|
| Live App Store | 1.2 (Nov 30) READY_FOR_SALE |
| TestFlight 1.2.1 (348) | VALID via ASC `a059f23f-18a9-4482-add8-3f4b31783eaa` |
| Production deploy | `backend-deploy-production` 50436891755 PASS |
| Auth fail-closed | signup/login 410; invalid token exactly Invalid Supabase token |
| Live AI smoke | PASS `llm_success_count=9` |
| Feature surfaces | PASS after retry of rolling-deploy timeout |
| Fingerprint | `ab26f74f` matches local `application_source_digest()` |
| EXT | 4/8, 4/8, 7/9 |
| Android / Play | none / 404 |

## Active queue

1. Owner install 1.2.1 (348) + HITL Sandbox restore/purchase  
2. EXT / Android / Play remain external  
3. Public App Store submit only after owner verification  
