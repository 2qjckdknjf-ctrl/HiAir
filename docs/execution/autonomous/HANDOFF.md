# HANDOFF — continue autonomous HiAir development

## Current goal

Close Dec 5 P0 release-evidence queue from PR #104 without inventing device/store PASS.

## Active task

Owner: Sandbox Apple restore / Premium entitlement on physical 347, then re-run Action + Insights + Restore UITests. Agent: keep independent source/docs work; locale risk-label fix is in branch (not live until API deploy).

## Last confirmed results

- Branch `cursor/dec5-release-evidence-closure-2026-12-05` @ `18200fea` (+ local uncommitted session work)
- Physical unlocked QA partial:
  - Dashboard **PASS** (2/2)
  - Catalog **PASS**
  - Restore **FAIL** (Apple auth / no final outcome)
  - Planner Action **FAIL** (premium-locked / missing `planner.action.time`)
  - Insights **FAIL** (`insights.primary.ready` timeout)
- RU explanation showed raw `low` on device; **fixed in source** via `localized_risk_level` + tests PASS
- Production API fingerprint still `1d1ec8f2`
- CORE-1202 / PRED-002 evidence / Dependabot / EXT inventories already landed this session

## Working branch

`cursor/dec5-release-evidence-closure-2026-12-05` in `/Users/alex/Projects/HIAir-main`

## Next concrete actions

1. Owner completes Sandbox Restore so Premium entitlement settles (or confirms free-tier acceptance criteria change — do not invent PASS).
2. Re-run:
   ```bash
   cd /Users/alex/Projects/HIAir-main/mobile/ios
   # UseDestinationArtifacts xctestrun under .evidence/.../physical-347/
   # HIAIR_RUN_PHYSICAL_QA=1
   # PhysicalActionDeliveryUITests + PhysicalRuntimePerformanceUITests + Restore
   ```
3. Owner decides production API deploy from main (+ merge locale fix) so RU copy and same-SHA gates can clear.
4. Owner completes EXT-003/004/005 Final evidence forms.

## Blockers

See `BLOCKERS.md`.

## Do not

- Touch legacy dirty `/Users/alex/Projects/HIAir`
- Merge/deploy/store submit without explicit owner instruction
- Mark device rows PASS from simulator, locked-device install, or Premium-gated failures alone
