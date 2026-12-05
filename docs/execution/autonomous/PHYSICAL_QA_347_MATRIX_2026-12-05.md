# Physical QA matrix — HiAir 1.2 / 347 — 2026-12-05

Device: iPhone UDID `00008150-001E4C911100C01C`  
Installed: HiAir **1.2 / 347** (confirmed; build not reinstalled by suite)  
Method: `xcodebuild test-without-building` + UseDestinationArtifacts xctestrun  
Evidence root: `.evidence/dec5-autonomous-2026-12-05/physical-347/`  
Production API during run: `deploy_git_sha=1d1ec8f2` (behind main `18200fea`)

## Results (honest)

| Flow | Result | Evidence |
|---|---|---|
| install/open (unlocked) | **PASS** | Session restored; dashboard/home tabs reachable |
| dashboard load + real risk | **PASS** (2/2) | `04-dashboard.xcresult`, `04-dashboard-test.log`; screenshot `dashboard-risk.png` |
| Store catalog monthly/yearly (no purchase) | **PASS** | `06-restore-catalog.xcresult` — catalog test passed (~5,99€ / 44,99€ observed in prior session notes) |
| Restore settles without purchase | **FAIL** | Same bundle — no final restore outcome / Apple auth prompt; owner Sandbox path required |
| Planner Action + calendar cancel | **FAIL** | `08-action-insights.xcresult` — missing `planner.action.time` (live Action configuration absent on this session) |
| Primary Insights &lt;8s | **FAIL** | `09b-insights.xcresult` — `insights.primary.ready` not within budget (likely Premium/paid Insights gate on this account) |
| RU localization (explanation) | **OBSERVED BUG** | Dashboard copy showed raw enum `low` in RU fallback (“уровень риска: low”); **source fix** applied in this branch (`localized_risk_level`); **not live on production API** until owner deploys newer SHA |
| Android | **BLOCKED** | No physical Android |
| Sandbox purchase / full Restore acceptance | **NOT RUN** | No owner Apple authentication / purchase authorization |

## Verdict

**NOT READY** for claiming full physical certification PASS. Partial unlocked-device evidence recorded. Status remains **BLOCKED** / **PARTIAL** until Restore + Planner Action + paid Insights (or honest free-tier acceptance criteria) clear, and production API SHA catch-up is owner-approved if same-SHA gates are required.
