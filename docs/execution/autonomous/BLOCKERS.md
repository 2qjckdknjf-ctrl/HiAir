# BLOCKERS — 2026-12-26

| ID | Class | Detail | Blocks | Next owner action |
|---|---|---|---|---|
| TF-INSTALL-348 | OWNER_APPROVAL_REQUIRED | Last observed device install 1.2 (347); 2026-12-26 iPhone unavailable; TF 1.2.1 (348) is VALID | Restore UX of #137 on device | Update from TestFlight, keep data |
| RESTORE-HITL | OWNER_APPROVAL_REQUIRED | Sandbox restore must run **outside** XCTest | Premium / Action / Insights | Follow restore root-cause audit |
| XCTEST-AUTOMATION | REAL_DEVICE_REQUIRED | Earlier 2026-12-19 UITest runner timed out enabling automation mode | Fresh physical XCTest | Unlock + approve automation if XCTest needed; restore remains HITL |
| EXT-003/004/005 | OWNER_APPROVAL_REQUIRED | 4/8, 4/8, 7/9 | Strict external | Signatures + screenshot packet |
| ANDROID-DEVICE | REAL_DEVICE_REQUIRED | adb present, no device attached | Android matrix | Connect device |
| #80 Play public | EXTERNAL_ACCESS_REQUIRED | HTTP 404 after Internal 305 upload | PUBLIC_CONFIRMED | Keep 305 on Internal; do not re-upload |
| PLAY-CLOSED-TEST | EXTERNAL_ACCESS_REQUIRED | Owner Console check 2026-12-26: 0 opted-in closed testers; production access disabled | Play production / public listing | Reach 12 opted-in testers for 14 consecutive days |
| PLAY-CONSOLE-LOGIN | EXTERNAL_ACCESS_REQUIRED | Play Console and App Store Connect browser sessions require owner login | Public listing / 1.2.1 review UI | Owner signs in if Console action is needed |
| DEP-ANDROID-AGP | TECHNICAL_BLOCKER | AGP 8.5.2 / Kotlin 1.9.24 blocks #116 core 1.16, #120 browser 1.10, #113/#117 Kotlin metadata 2.2/2.3 | Remaining Android Dependabot | Plan AGP + Kotlin upgrade off the release train |
| DEP-CF-CONTAINERS | OWNER_APPROVAL_REQUIRED | #127 0.0.28→0.3.7 held | Optional infra bump | Controlled staging smoke |
| APP-REVIEW-1.2.1 | OWNER_APPROVAL_REQUIRED | Public 1.2 already live; 1.2.1 not submitted | Store 1.2.1 | Device HITL first, then explicit submit |

### Cleared

| ID | Detail |
|---|---|
| TF-348-MISSING | 1.2 train closed; shipped **1.2.1 (348)** VALID instead |
| RESTORE-XCTEST-LOOP | Restore UITests XCTSkip; Apple sheet not opened by agent on 2026-12-19 |
| AUTH-LEGACY-PROD | Production leftover `HIAIR_AUTH_LEGACY_ENABLED` closed by PR #141; live 410 confirmed |
| AUTH-401-LEAK | PR #142 deployed; live invalid bearer is exactly `Invalid Supabase token` |
| APPLE-SIGNIN-CONTAINER-ENV | PR #142 maps/forwards Apple Sign In keys |
| DEPLOY-401-FLAKE | Post-deploy feature smoke PASS on `96d31a89` |
| SMOKE-RESTART-TIMEOUT | PR #145 retries Cloudflare container-restart 500s and read timeouts |
| PYTEST-PROD-DB | PR #147 deployed; local pytest/gate refuse production pooler |
| CHECKOUT-PERSIST-CREDS | PR #144 set persist-credentials false on remaining Actions checkouts |
| ACTIONS-CHECKOUT-NODE | #112 checkout 7 and #109 setup-node 7 merged; production deploy 50433066535 PASS |
| SMOKE-POST-RETRY | PR #156/#157 method-aware smoke retries merged; live API fab427f6 |
| PLAY-INTERNAL-305 | Signed 1.2.0 (305) uploaded to Internal; public listing still 404 |
