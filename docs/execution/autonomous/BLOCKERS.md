# BLOCKERS — 2026-12-06

| ID | Class | Detail | Blocks | Next owner action |
|---|---|---|---|---|
| XCTEST-LOCALAUTH | REAL_DEVICE_REQUIRED | UITest runner fails init: LocalAuthentication cancelled («Аутентификация отменена») | Physical matrix re-run | Keep device unlocked; approve XCTest/automation prompt |
| RESTORE-APPLE-AUTH | OWNER_APPROVAL_REQUIRED | Restore previously FAIL without final StoreKit outcome | HIAIR-RESTORE-308, Premium | Sandbox Apple restore settlement |
| PREMIUM-SURFACES-347 | REAL_DEVICE_REQUIRED | Action/Insights need Premium entitlement | REL-001 full PASS, HI-1203 | Restore Premium then re-run |
| EXT-003 | OWNER_APPROVAL_REQUIRED | Signed legal still open (4/8) | Strict external | Attach signed legal |
| EXT-004 | OWNER_APPROVAL_REQUIRED | Rotation/access approvals open (4/8) | Strict external | Attach approvals |
| EXT-005 | OWNER_APPROVAL_REQUIRED | Final screenshot packet open (7/9) | Strict external | Attach final packet |
| ANDROID-DEVICE | REAL_DEVICE_REQUIRED | No adb device | Android matrix | Connect device |
| #80 Play public | EXTERNAL_ACCESS_REQUIRED | Play storefront 404 | PUBLIC_CONFIRMED CTA | Live storefront 200 |

### Cleared

| ID | Detail |
|---|---|
| API-BEHIND-MAIN | production `282744e3` |
| AI-LIVE-24H | smoke PASS |
| QA-STATUS-PARSE | Status line now matches readiness regex |
| RELEASE-HIAIRTESTS-BUILD | HiAirPhysicalInstalled scheme avoids Release `@testable` clash |
