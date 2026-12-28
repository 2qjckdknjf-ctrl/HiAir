# BLOCKERS — 2026-12-28

| ID | Class | Detail | Blocks | Next owner action |
|---|---|---|---|---|
| TF-MATRIX-350 | REAL_DEVICE_REQUIRED | iPhone app list reads 1.2.1 (350); launch/UI observation blocked by lock; matrix NOT PASS | Restore / Action / Insights | Unlock and run physical 350 scenario |
| RESTORE-HITL | OWNER_APPROVAL_REQUIRED | Sandbox restore must run **outside** XCTest | Premium / Action / Insights | Follow restore root-cause audit on 350 |
| XCTEST-AUTOMATION | REAL_DEVICE_REQUIRED | UITest runner is installed; restore remains HITL | Fresh physical XCTest | Do not run restore under Automation Mode |
| MANUAL-RELEASE-121 | OWNER_APPROVAL_REQUIRED | 1.2.1 (350) PENDING_DEVELOPER_RELEASE / MANUAL; public still 1.2 (347) | Public 1.2.1 | Explicit owner release instruction |
| PLAY-INVENTORY | EXTERNAL_ACCESS_REQUIRED | Independent highest-used versionCode unavailable; Console login and local SA JSON missing | Next Android candidate | Fresh Play inventory; do not hardcode 306 |
| PLAY-ALPHA-307 | OWNER_APPROVAL_REQUIRED | Owner report: 307 Alpha draft, 305 Internal; not independently re-read | Android acceptance identity | Confirm 307 in Console / on device |
| ANDROID-DEVICE | REAL_DEVICE_REQUIRED | adb devices empty | Android matrix | Connect device |
| #80 Play public | EXTERNAL_ACCESS_REQUIRED | HTTP 404 | PUBLIC_CONFIRMED | Closed testing / production access remain owner gates |
| PLAY-CONSOLE-LOGIN | EXTERNAL_ACCESS_REQUIRED | Play Console requires owner login | Independent Play inventory | Owner signs in if Console facts are needed |
| EXT-003/004/005 | OWNER_APPROVAL_REQUIRED | 4/8, 4/8, 7/9 | Strict external | Signatures + screenshot packet |
| PR-160-OPEN | OWNER_APPROVAL_REQUIRED | #160 OPEN at 1be3607a; not merged | versionCode CI guard on main | Review/merge separately; this reconcile does not merge |
| DEP-ANDROID-AGP | TECHNICAL_BLOCKER | AGP 8.5.2 / Kotlin 1.9.24 blocks remaining Android Dependabot | Remaining Android Dependabot | Plan AGP + Kotlin upgrade off the release train |
| DEP-CF-CONTAINERS | OWNER_APPROVAL_REQUIRED | #127 held | Optional infra bump | Controlled staging smoke |
