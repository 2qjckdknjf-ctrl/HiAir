# CURRENT_STATE — HiAir autonomous

Updated: 2026-12-05 Europe/Madrid  
Worktree: `/Users/alex/Projects/HIAir-main`  
Branch tip (feature): `1a4de3f5`  
**main / production deploy SHA:** `282744e3174ce9aac48c5042c2e90583acaef38e` (PR #125)

## Plan source

- `docs/roadmap/HIAIR_MASTER_SPEC_2026_2027.md`
- `docs/roadmap/HIAIR_PLAN_AMENDMENT_2026-09-23.md`
- Dec 5 packet: `docs/execution/AI_RECONCILIATION_CURSOR_TASKS_2026-12-02.md`
- Delivery registry: `docs/_operator/DELIVERY_REGISTRY.json`

## Verified facts this session

| Surface | Fact |
|---|---|
| main | `282744e3` (PR #125 merged) |
| Production API `deploy_git_sha` | **`282744e3`** (was `1d1ec8f2`) |
| Live AI smoke (`--require-live-ai`) | **PASS** (`llm_success_count=7`) |
| EXT closure | 4/8, 4/8, 7/9 — NOT_READY (signatures/approvals/packet) |
| Physical iPhone | connected; XCTest often blocked while Locked |
| Physical Android | unavailable |
| Play public | 404 for `com.hiair` / `com.hiair.app` |

## Active queue

See `TASK_REGISTRY.json`.
