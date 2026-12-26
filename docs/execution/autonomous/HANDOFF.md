# HANDOFF — continue autonomous HiAir development

## Current goal

Install TestFlight **1.2.1 (348)** and complete HITL Sandbox restore/purchase outside XCTest. Keep Play **1.2.0 (305)** on Internal. Do not re-upload 305, do not promote it to Production, and do not claim READY_FOR_RELEASE.

## Last confirmed results (2026-12-26)

- Live App Store **1.2** READY_FOR_SALE via ASC
- TestFlight **1.2.1 (348)** VALID / READY_FOR_BETA_TESTING; ASC id `a059f23f-18a9-4482-add8-3f4b31783eaa`
- Production API `fab427f6808acbb26c396470a60e319bfee00b4c` (PR #156 deploy `51930928274`); fingerprint `ff665c920c2e9ec8732d5bd8f6bd79add52f06dba90b215e7bf4597ec213e555`
- Live homepage `https://hiair.io` shows Version 1.2
- Production auth fail-closed: `/api/auth/signup` and `/login` return **410**; invalid bearer returns exactly **Invalid Supabase token**
- Play Internal **1.2.0 (305)** upload SUCCESS; public Play storefront **404**; production re-upload of 305 failed because the version code is already used
- Owner Console check 2026-12-26: closed testing has **0 opted-in** testers; production access requires **12 opted-in testers for 14 consecutive days**
- Physical iPhone unavailable on 2026-12-26; last installed observation **1.2 (347)**; do not retry restore under XCTest
- EXT 4/8, 4/8, 7/9; evidence INCOMPLETE; no adb device
- Android emulator store screenshots 9/9 phone + tablet, including Auth and phone paywall Close

## Next

1. Owner: TestFlight update to **1.2.1 (348)** (keep app data)
2. HITL restore/purchase per `docs/audit/RESTORE_APPLE_AUTH_ROOT_CAUSE_2026-12-12.md`
3. Action/Insights after Premium
4. EXT signatures; Android device
5. Play closed testing: 12 opted-in testers for 14 consecutive days; do not promote 305 now
6. Physical acceptance of 348 and 305 per `docs/release/qa/PHYSICAL_ACCEPTANCE_348_305_2026-12-26.md` — NOT RUN without devices
7. Public App Store 1.2.1 submit only after owner device verification; owner is preparing the ASC draft

## Do not

- Run restore XCTests / enter Apple password while Automation Mode is on
- Invent PASS / forge EXT signatures
- Submit 1.2.1 to App Review without owner verification
- Sideload the local 1.2 (348) IPA as a substitute for TestFlight 1.2.1 (348)
- Re-upload Play versionCode 305; it is already used
- Promote 305 to Production before the 12/14 closed-test gate and physical Android acceptance
- Create a duplicate ASC 1.2.1 draft
- Run local pytest or `run_backend_gate.py` against production `DATABASE_URL`
