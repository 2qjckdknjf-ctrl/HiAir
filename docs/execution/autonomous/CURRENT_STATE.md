# CURRENT_STATE — HiAir autonomous

Updated: 2026-12-26 Europe/Madrid  
Worktree: `/Users/alex/Projects/HIAir-main`  
**production API:** `fab427f6808acbb26c396470a60e319bfee00b4c`  
**main at API deploy:** `fab427f6808acbb26c396470a60e319bfee00b4c`  
**TestFlight:** 1.2.1 (348) VALID / READY_FOR_BETA_TESTING  
**device install:** last observation 1.2 (347); 2026-12-26 iPhone unavailable

## Verified this session

| Surface | Fact |
|---|---|
| Live App Store | 1.2 READY_FOR_SALE (ASC 2026-12-26) |
| TestFlight 1.2.1 (348) | VALID via ASC `a059f23f-18a9-4482-add8-3f4b31783eaa` |
| Production deploy | `backend-deploy-production` 51930928274 PASS |
| Auth fail-closed | signup 410; invalid token exactly Invalid Supabase token |
| Live AI smoke | PASS `llm_success_count=2` after live recompute-risk |
| Website | hiair.io Version 1.2; terms/privacy 200 |
| Feature / health / subscription smokes | PASS on fab427f6 |
| Fingerprint | `ff665c92` matches local `application_source_digest()` |
| Play Internal | 1.2.0 (305) upload SUCCESS run 51931495258 |
| Play public | HTTP 404; production re-upload of 305 failed, version code already used |
| Play closed testing | Owner Console 2026-12-26: 0 opted-in; production access needs 12 opted-in for 14 days |
| Physical iPhone 2026-12-26 | CoreDevice unavailable |
| EXT | 4/8, 4/8, 7/9; evidence INCOMPLETE |
| Android | emulator store 9/9; no physical device; local unit tests PASS |
| External readiness | MISSING=0, BLOCKED=1; 3 PASS / 30 unresolved |

## Active queue

1. Owner install 1.2.1 (348) + HITL Sandbox restore/purchase  
2. EXT / Android device  
3. Play closed testing 12/14; do not re-upload or promote 305 now  
4. Physical acceptance 348 and 305 — NOT RUN without devices  
5. Public App Store 1.2.1 submit only after owner device verification; owner prepares ASC draft  
