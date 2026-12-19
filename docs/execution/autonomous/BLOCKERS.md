# BLOCKERS — 2026-12-19

| ID | Class | Detail | Blocks | Next owner action |
|---|---|---|---|---|
| TF-INSTALL-348 | OWNER_APPROVAL_REQUIRED | Device still on 1.2 (347); TF 1.2.1 (348) is VALID | Restore UX of #137 on device | Update from TestFlight, keep data |
| RESTORE-HITL | OWNER_APPROVAL_REQUIRED | Sandbox restore must run **outside** XCTest | Premium / Action / Insights | Follow restore root-cause audit |
| XCTEST-AUTOMATION | REAL_DEVICE_REQUIRED | Earlier 2026-12-19 UITest runner timed out enabling automation mode | Fresh physical XCTest | Unlock + approve automation if XCTest needed; restore remains HITL |
| EXT-003/004/005 | OWNER_APPROVAL_REQUIRED | 4/8, 4/8, 7/9 | Strict external | Signatures + screenshot packet |
| ANDROID-DEVICE | REAL_DEVICE_REQUIRED | adb present, no device attached | Android matrix | Connect device |
| #80 Play public | EXTERNAL_ACCESS_REQUIRED | HTTP 404 | PUBLIC_CONFIRMED | Publish storefront |
| DEP-ANDROID-AGP | TECHNICAL_BLOCKER | androidx.browser 1.10 needs AGP 8.9.1+ | #120/#related | Plan AGP upgrade |
| DEP-CF-CONTAINERS | OWNER_APPROVAL_REQUIRED | #127 0.0.28→0.3.7 held | Optional infra bump | Controlled staging smoke |
| APP-REVIEW-1.2.1 | OWNER_APPROVAL_REQUIRED | Public submission not requested | Store 1.2.1 | Explicit owner submit after HITL |
| AUTH-401-LEAK | TECHNICAL_BLOCKER | Live invalid bearer still returns decoder internals on `66c2a5be` | Honest 401 | Deploy follow-up redaction |
| APPLE-SIGNIN-CONTAINER-ENV | TECHNICAL_BLOCKER | Worker secrets synced, container forward missing | Apple account deletion | Deploy Worker CONTAINER_ENV_KEYS follow-up |

### Cleared

| ID | Detail |
|---|---|
| TF-348-MISSING | 1.2 train closed; shipped **1.2.1 (348)** VALID instead |
| RESTORE-XCTEST-LOOP | Restore UITests XCTSkip; Apple sheet not opened by agent on 2026-12-19 |
| AUTH-LEGACY-PROD | Production leftover `HIAIR_AUTH_LEGACY_ENABLED` closed by PR #141; live 410 confirmed |
| DEPLOY-401-FLAKE | Post-deploy feature smoke PASS on `66c2a5be` |
