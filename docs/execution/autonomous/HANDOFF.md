# HANDOFF — continue autonomous HiAir development

## Current goal

Install TestFlight **1.2.1 (348)** and complete HITL Sandbox restore/purchase outside XCTest. Do not claim READY_FOR_RELEASE.

## Last confirmed results (2026-12-21)

- Live App Store **1.2** (Nov 30) via `https://apps.apple.com/app/id6773610034` and ASC `READY_FOR_SALE`
- TestFlight **1.2.1 (348)** VALID / READY_FOR_BETA_TESTING; ASC id `a059f23f-18a9-4482-add8-3f4b31783eaa`
- Production API `b286ffa18e27b2a037c99bd391462d5879d3d9aa` (PR #153 deploy `50462945280`); fingerprint `ff665c920c2e9ec8732d5bd8f6bd79add52f06dba90b215e7bf4597ec213e555`
- Live homepage `https://hiair.io` shows Version 1.2; Play storefront still unpublished
- Production auth fail-closed: `/api/auth/signup` and `/login` return **410**; invalid bearer returns exactly **Invalid Supabase token**
- Physical iPhone paired; installed app still **1.2 (347)** from the 2026-12-19 unlocked observation; 2026-12-21 the phone was locked so version re-read waited; dashboard observation showed live RU risk **20 / Низкий**; do not retry restore under XCTest
- EXT 4/8, 4/8, 7/9; evidence INCOMPLETE; Play 404; no adb device
- Android emulator store screenshots 9/9 phone + tablet, including Auth and phone paywall Close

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
- Sideload the local 1.2 (348) IPA as a substitute for TestFlight 1.2.1 (348)
- Run local pytest or `run_backend_gate.py` against production `DATABASE_URL`
