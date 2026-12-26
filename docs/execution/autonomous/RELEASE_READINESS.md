# RELEASE_READINESS — 2026-12-26

| Gate | Status |
|---|---|
| Production deploy SHA | `fab427f6` |
| Production API fingerprint | **PASS** (`ff665c92`) |
| Live AI smoke | **PASS** (`llm_success_count=2`) |
| Public website store identity | **PASS** (hiair.io Version 1.2) |
| Feature / health / subscription smokes | **PASS** |
| Production auth fail-closed | **PASS** (legacy 410; invalid token exactly Invalid Supabase token) |
| Pytest / local gate DB isolation | **PASS** (PR #147 deployed) |
| iOS candidate build | TestFlight **1.2.1 (348)** VALID; device last observed **347** |
| Public App Store | **1.2 READY_FOR_SALE**; 1.2.1 not submitted |
| Physical device matrix | **BLOCKED / PARTIAL** |
| EXT-003/004/005 | **NOT_READY** (4/8, 4/8, 7/9) |
| Android physical | **BLOCKED** |
| Android emulator store screenshots | **PASS** 9/9 phone + tablet, including Auth and paywall Close |
| Play Internal 305 | **PASS** upload run 51931495258; do not re-upload |
| Play closed testing | **BLOCKED** (owner Console: 0 opted-in; need 12 for 14 days) |
| Play public | **404** |
| Physical 348 / 305 acceptance | **NOT RUN** |
| Public 1.2.1 submit | **not performed** |

**Overall: READY_FOR_OWNER_ACTION — not public-store ready.**
