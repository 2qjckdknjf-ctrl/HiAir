# HANDOFF — continue autonomous HiAir development

## Current goal

Install TestFlight **1.2.1 (348)** and complete HITL Sandbox restore/purchase outside XCTest. Do not claim READY_FOR_RELEASE.

## Last confirmed results (2026-12-19)

- Live App Store **1.2 READY_FOR_SALE** (train 1.2 closed)
- TestFlight **1.2.1 (348)** VALID / READY_FOR_BETA_TESTING; ASC id `a059f23f-18a9-4482-add8-3f4b31783eaa`
- Production API `66c2a5bee0b68491f9a6b3a65284699b4ef49294` (PR #141)
- Production auth fail-closed: `/api/auth/signup` and `/login` return **410**
- Live invalid bearer is **401**, but currently leaks decoder internals (`SUPABASE_JWT_SECRET is not configured`) until follow-up redaction deploys
- Post-deploy smoke PASS with `--require-live-ai` (`llm_success_count=4`); feature surfaces PASS
- Dependabot #133 and #138 merged
- Physical iPhone connected; installed app still **1.2 (347)**; do not retry restore under XCTest
- EXT 4/8, 4/8, 7/9; Play lookup timed out this pass; no adb device
- `hiair-api-cloudflare` run 50426926121 failed because Apple Sign in secrets were not mapped; production deploy synced those Worker secrets, but the Worker still does not forward them into the API container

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
