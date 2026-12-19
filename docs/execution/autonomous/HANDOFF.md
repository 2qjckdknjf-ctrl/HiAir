# HANDOFF — continue autonomous HiAir development

## Current goal

Ship restore Apple-auth hardening (build **348**), then owner HITL Sandbox restore/purchase outside XCTest. Do not claim READY_FOR_RELEASE until HITL Premium + physical matrix close.

## Active task

**Agent done for restore loop:** root cause fixed in code + UITests no longer open Apple password sheet under Automation Mode.  
**Owner next:** install TestFlight **1.2 (348)** → HITL restore/purchase per `docs/audit/RESTORE_APPLE_AUTH_ROOT_CAUSE_2026-12-12.md`.

## Last confirmed results (2026-12-12)

- Production API `deploy_git_sha=db614369105ded98ffa4d5e82ceaf2660e21c6f4` (cryptography #135); live-AI smoke PASS
- Physical iPhone connected: dashboard + catalog PASS; Restore/Action/Insights blocked by expired Sandbox + Automation Mode conflict (not code hang alone)
- Branch `fix/ios-restore-apple-auth-hardening`: build 348, SubscriptionServiceTests 26/26 PASS
- HOLD Dependabot: #120 AGP, #127 containers, billing/health-connect majors; #133 upload-artifact still open if CI stuck

## Working tree

`/Users/alex/Projects/HIAir-main` — `fix/ios-restore-apple-auth-hardening` off `hiair/main`.

## Next

1. Merge restore hardening PR → Xcode Cloud / TestFlight **348**
2. Owner HITL: quit UITest runner → Sandbox Apple ID → Restore or new Sandbox purchase
3. Re-run Action/Insights after Premium active
4. EXT signatures / Android / Play 200 remain owner/external

## Do not

- Run restore XCTests / tap Restore while Automation Mode is on  
- Invent PASS / forge EXT signatures  
- Merge #120 without AGP upgrade / blind-merge #127  
