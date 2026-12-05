# CURRENT_STATE — HiAir autonomous

Updated: 2026-12-05 Europe/Madrid  
Worktree: `/Users/alex/Projects/HIAir-main`  
Branch: `cursor/dec5-release-evidence-closure-2026-12-05`  
HEAD: `18200fea1cbb3fc54d69b3e710fa8fccd7faa1c4` (= `origin/main` / `hiair/main`) + local uncommitted session work

## Plan source

- Canonical product plan: `docs/roadmap/HIAIR_MASTER_SPEC_2026_2027.md`
- Active amendment queue: `docs/roadmap/HIAIR_PLAN_AMENDMENT_2026-09-23.md` (§ Единая очередь 2026-10-23)
- Dec 2–5 Cursor packet (planning PR #104): `docs/execution/AI_RECONCILIATION_CURSOR_TASKS_2026-12-02.md` + `docs/task-backlog.md` § «Сверка 3–5 декабря 2026»
- Delivery registry: `docs/_operator/DELIVERY_REGISTRY.json`

## Verified facts this session

| Surface | Fact |
|---|---|
| main | `18200fea` (#123 build 347 + #124 Safari polish MERGED) |
| Production API `deploy_git_sha` | `1d1ec8f24affe4307c5b62ef71834bdaaffe0122` (behind main) |
| Live AI smoke (`--require-live-ai`) | FAIL: `llm_success_count=0` in 24h window |
| External readiness credentials | MISSING=0 |
| Real-device QA gate | **BLOCKED** / partial unlocked evidence (see PHYSICAL_QA matrix) |
| Physical iPhone `00008150-001E4C911100C01C` | unlocked; HiAir **1.2 / 347**; dashboard+catalog PASS; Restore/Action/Insights FAIL |
| Physical Android | unavailable |
| RU risk label in expl.fallback | source fixed (`localized_risk_level`); not live until API deploy |
| Docker Sandboxes CLI | not installed on this host → Sandboxes CVE N/A here |
| Cloudflare containers Dependabot | npm directory coverage added |

## Active queue

See `TASK_REGISTRY.json`. Remaining agent-executable work is exhausted without owner Apple Sandbox / API deploy / EXT signatures / Android device.
