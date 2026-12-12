# BLOCKERS — 2026-12-12

| ID | Class | Detail | Blocks | Next owner action |
|---|---|---|---|---|
| RESTORE-HITL | OWNER_APPROVAL_REQUIRED | Sandbox sub expired + Apple sheet must run **outside** XCTest | Premium / Action / Insights | Follow `docs/audit/RESTORE_APPLE_AUTH_ROOT_CAUSE_2026-12-12.md` on build 348 |
| XCTEST-LOCALAUTH | REAL_DEVICE_REQUIRED | Automation Mode breaks Apple password entry | Restore UITests | Do not automate restore; HITL only |
| EXT-003/004/005 | OWNER_APPROVAL_REQUIRED | 4/8, 4/8, 7/9 | Strict external | Signatures + screenshot packet |
| ANDROID-DEVICE | REAL_DEVICE_REQUIRED | No adb | Android matrix | Connect device |
| #80 Play public | EXTERNAL_ACCESS_REQUIRED | HTTP 404 | PUBLIC_CONFIRMED | Publish storefront |
| DEP-ANDROID-AGP | TECHNICAL_BLOCKER | androidx.browser 1.10 needs AGP 8.9.1+ | #120/#related | Plan AGP upgrade |
| DEP-CF-CONTAINERS | OWNER_APPROVAL_REQUIRED | #127 0.0.28→0.3.7 held | Optional infra bump | Controlled staging smoke |

### Cleared

| ID | Detail |
|---|---|
| CRYPTO-51 / #135 | Merged + production deploy + smoke PASS (`db614369`) |
| ACTIONS #134 | setup-java 5→6 merged |
| IPHONE-UNAVAILABLE | Device connected 2026-12-12; dashboard/catalog PASS |
| RESTORE-XCTEST-LOOP | Restore UITests now XCTSkip; agent must not reopen Apple sheet under automation |
