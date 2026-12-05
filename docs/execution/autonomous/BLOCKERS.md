# BLOCKERS — 2026-12-05 (post PR #125 / API deploy)

| ID | Class | Detail | Blocks | Next owner action |
|---|---|---|---|---|
| DEV-LOCK-XCTEST | REAL_DEVICE_REQUIRED | iPhone connected but XCTest preflight often waits on **Unlock iPhone to Continue** (devicectl launch may still succeed) | Restore/Action/Insights re-run | Keep device unlocked for XCTest session |
| RESTORE-APPLE-AUTH | OWNER_APPROVAL_REQUIRED | Restore UITest previously FAIL: no final StoreKit restore outcome | HIAIR-RESTORE-308, Premium surfaces | Sandbox Apple Account restore settlement |
| PREMIUM-SURFACES-347 | REAL_DEVICE_REQUIRED | Action/Insights FAIL without Premium entitlement | HIAIR-REL-001 full PASS, HI-1203 | Restore Premium then re-run |
| EXT-003 | OWNER_APPROVAL_REQUIRED | Signed legal review + policy approval still open (4/8) | Strict external closure | Attach signed legal artifact |
| EXT-004 | OWNER_APPROVAL_REQUIRED | Rotation cadence + access model approvals open (4/8) | Strict external closure | Attach governance approvals |
| EXT-005 | OWNER_APPROVAL_REQUIRED | Final screenshot/visual packet attach open (7/9) | Strict external closure | Attach final screenshot set / packet |
| ANDROID-DEVICE | REAL_DEVICE_REQUIRED | No adb device | Android matrix | Connect device |
| #80 Play public | EXTERNAL_ACCESS_REQUIRED | play.google.com `com.hiair` / `com.hiair.app` → **404** | Web PUBLIC_CONFIRMED CTA | Publish/verify public storefront |

### Cleared this cycle

| ID | Detail |
|---|---|
| API-BEHIND-MAIN | Cleared — production `deploy_git_sha=282744e3` |
| AI-LIVE-24H | Cleared for current probe — smoke PASS with `llm_success_count=7` |
| HIAIR-LOCALE undeployed | Cleared — live on production after #125 deploy |
