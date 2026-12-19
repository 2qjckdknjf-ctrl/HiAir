# CURRENT_STATE — HiAir autonomous

Updated: 2026-12-19 Europe/Madrid  
Worktree: `/Users/alex/Projects/HIAir-main`  
**production API:** `b286ffa18e27b2a037c99bd391462d5879d3d9aa`  
**main at API deploy:** `b286ffa18e27b2a037c99bd391462d5879d3d9aa`  
**main now:** `49def35947c9a2b2cdf20aec782baac8d327b67f` (#154 website Version 1.2)  
**TestFlight:** 1.2.1 (348) VALID / READY_FOR_BETA_TESTING  
**device install:** 1.2 (347)

## Verified this session

| Surface | Fact |
|---|---|
| Live App Store | 1.2 READY_FOR_SALE |
| TestFlight 1.2.1 (348) | VALID via ASC `a059f23f-18a9-4482-add8-3f4b31783eaa` |
| Production deploy | `backend-deploy-production` 50462945280 PASS |
| Auth fail-closed | signup 410; invalid token exactly Invalid Supabase token |
| Live AI smoke | PASS `llm_success_count=14` |
| Website | hiair.io Version 1.2 |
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
