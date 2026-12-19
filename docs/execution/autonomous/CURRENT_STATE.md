# CURRENT_STATE — HiAir autonomous

Updated: 2026-12-19 Europe/Madrid  
Worktree: `/Users/alex/Projects/HIAir-main`  
**production API:** `580fd4df3e0fbb8758a7e6ddbcd3663d5a639706`  
**main at API deploy:** `580fd4df3e0fbb8758a7e6ddbcd3663d5a639706`  
**TestFlight:** 1.2.1 (348) VALID / READY_FOR_BETA_TESTING  
**device install:** 1.2 (347)

## Verified this session

| Surface | Fact |
|---|---|
| Live App Store | 1.2 READY_FOR_SALE |
| TestFlight 1.2.1 (348) | VALID via ASC `a059f23f-18a9-4482-add8-3f4b31783eaa` |
| Production deploy | `backend-deploy-production` 50440914772 PASS |
| Auth fail-closed | signup/login 410; invalid token exactly Invalid Supabase token |
| Live AI smoke | PASS `llm_success_count=11` |
| Feature surfaces | PASS |
| Fingerprint | `ff665c92` matches local `application_source_digest()` |
| Pytest isolation | local suite no longer loads production `.env.local` DB |
| Physical 347 dashboard | unlocked launch; live RU risk 20 / Низкий; not full matrix PASS |
| EXT | 4/8, 4/8, 7/9; evidence INCOMPLETE |
| Android / Play | emulator screenshots 9/9 phone+tablet including Auth and paywall Close / Play 404, no physical device |

## Active queue

1. Owner install 1.2.1 (348) + HITL Sandbox restore/purchase  
2. EXT / Android / Play remain external  
3. Public App Store submit only after owner verification  
