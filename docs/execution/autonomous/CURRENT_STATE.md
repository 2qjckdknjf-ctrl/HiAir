# CURRENT_STATE — HiAir autonomous

Updated: 2026-12-12 Europe/Madrid  
Worktree: `/Users/alex/Projects/HIAir-main`  
**production API:** `db614369105ded98ffa4d5e82ceaf2660e21c6f4`  
**active branch:** `fix/ios-restore-apple-auth-hardening` (build **348**)

## Verified this session

| Surface | Fact |
|---|---|
| Live AI smoke | PASS (`llm_success_count=5`) |
| External readiness | MISSING=0, BLOCKED=1 (physical matrix Status) |
| Physical dashboard/catalog | PASS on UDID `00008150-…` / TF 347 |
| Restore Apple password loop | Root-caused; code+HITL path fixed for 348 |
| SubscriptionServiceTests | 26/26 PASS |
| Android / Play | none / 404 |

## Active queue

1. Merge + TestFlight 348  
2. Owner HITL Sandbox restore/purchase  
3. EXT / Android / Play remain external  
