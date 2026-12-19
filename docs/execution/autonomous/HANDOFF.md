# HANDOFF — continue autonomous HiAir development

## Current goal

Install TestFlight **1.2.1 (348)** and complete HITL Sandbox restore/purchase outside XCTest. Do not claim READY_FOR_RELEASE.

## Last confirmed results (2026-12-19)

- Live App Store **1.2** (Nov 30) via `https://apps.apple.com/app/id6773610034` and ASC `READY_FOR_SALE`
- TestFlight **1.2.1 (348)** VALID / READY_FOR_BETA_TESTING; ASC id `a059f23f-18a9-4482-add8-3f4b31783eaa`
- Production API `92ef4b1fe07e7e79ac6218bb620e4b9f3075b92b` (PR #109); fingerprint `ab26f74f5c4d19c54efcd1080d19d98092dfef70db5868518f85cb9c5839055e`
- Production auth fail-closed: `/api/auth/signup` and `/login` return **410**; invalid bearer returns exactly **Invalid Supabase token**
- Post-deploy smoke PASS with `--require-live-ai` (`llm_success_count=8`); feature surfaces PASS
- Backend Deploy Production 50433066535 PASS; `hiair-api-cloudflare` 50433066487 cancelled in 2s because production deploy already held the same concurrency group
- Dependabot #112 checkout 7 and #109 setup-node 7 merged
- Physical iPhone connected and unlocked; installed app still **1.2 (347)**; do not retry restore under XCTest
- EXT 4/8, 4/8, 7/9; Play 404; no adb device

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
