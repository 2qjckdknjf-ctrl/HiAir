# HANDOFF — continue autonomous HiAir development

## Current goal

Install TestFlight **1.2.1 (348)** and complete HITL Sandbox restore/purchase outside XCTest. Do not claim READY_FOR_RELEASE.

## Last confirmed results (2026-12-19)

- Live App Store **1.2 READY_FOR_SALE** (train 1.2 closed)
- TestFlight **1.2.1 (348)** VALID / READY_FOR_BETA_TESTING; ASC id `a059f23f-18a9-4482-add8-3f4b31783eaa`; Xcode Cloud run 348 SUCCEEDED; source `ac0d1b33`; merge `ab68143f` (#139)
- Production API still `db614369` (iOS-only release; backend tree unchanged)
- Physical iPhone connected, unlocked; installed app still **1.2 (347)**; XCTest automation mode timed out twice on 2026-12-19 — do not retry restore under automation
- EXT 4/8, 4/8, 7/9; Play 404; no adb
- Live-AI 24h window `llm_success_count=0` (quiet); non-strict smoke PASS

## Next

1. Owner: TestFlight update to **1.2.1 (348)** (keep app data)
2. HITL restore/purchase per `docs/audit/RESTORE_APPLE_AUTH_ROOT_CAUSE_2026-12-12.md`
3. Action/Insights after Premium
4. EXT signatures; Android device; Play 200
5. Public App Store submit only after owner verification

## Do not

- Run restore XCTests / enter Apple password while Automation Mode is on
- Invent PASS / forge EXT signatures
- Submit 1.2.1 to App Review without owner verification
