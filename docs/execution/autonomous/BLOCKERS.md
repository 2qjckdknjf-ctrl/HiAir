# BLOCKERS — 2026-12-07

| ID | Class | Detail | Blocks | Next owner action |
|---|---|---|---|---|
| IPHONE-UNAVAILABLE | REAL_DEVICE_REQUIRED | UDID `00008150-001E4C911100C01C` **unavailable** | Physical matrix | Reconnect + unlock device |
| XCTEST-LOCALAUTH | REAL_DEVICE_REQUIRED | Prior session: LocalAuthentication cancelled | XCTest UITests | Approve automation/biometry prompt |
| RESTORE-APPLE-AUTH | OWNER_APPROVAL_REQUIRED | Restore not settled | Premium surfaces | Sandbox Apple restore |
| EXT-003/004/005 | OWNER_APPROVAL_REQUIRED | 4/8, 4/8, 7/9 | Strict external | Signatures + screenshot packet |
| ANDROID-DEVICE | REAL_DEVICE_REQUIRED | No adb | Android matrix | Connect device |
| #80 Play public | EXTERNAL_ACCESS_REQUIRED | HTTP 404 | PUBLIC_CONFIRMED | Publish storefront |
| DEP-ANDROID-AGP | TECHNICAL_BLOCKER | androidx.browser 1.10 needs AGP 8.9.1+ | #120/#related | Plan AGP upgrade |
| DEP-CF-CONTAINERS | OWNER_APPROVAL_REQUIRED | #127 0.0.28→0.3.7 held | Optional infra bump | Controlled staging smoke |

### Cleared

| ID | Detail |
|---|---|
| CRYPTO-51 | #126 merged + production deploy + smoke PASS |
| ACTIONS-PATCHES | #110/#111/#114/#115 merged |
