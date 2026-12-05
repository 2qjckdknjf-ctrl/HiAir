# BLOCKERS — 2026-12-05

| ID | Class | Detail | Blocks | Next owner action |
|---|---|---|---|---|
| RESTORE-APPLE-AUTH | OWNER_APPROVAL_REQUIRED / REAL_DEVICE | Restore UITest FAIL: no final StoreKit restore outcome (Apple sign-in / Sandbox account) on UDID `00008150-001E4C911100C01C` | HIAIR-RESTORE-308, paid Insights/Action rows | Complete Sandbox Apple Account restore settlement on device; do not invent PASS |
| PREMIUM-SURFACES-347 | REAL_DEVICE_REQUIRED | Planner Action (`planner.action.time`) and Insights (`insights.primary.ready`) FAIL on current session — Action config is behind `activityPremiumLocked`; paid Insights needs non-empty summary | HIAIR-REL-001 full PASS, HI-1203 paid path | Restore/confirm Premium entitlement on candidate account, then re-run Action + Insights UITests |
| API-BEHIND-MAIN | OWNER_APPROVAL_REQUIRED | Production `deploy_git_sha=1d1ec8f2` while main=`18200fea` | Same-SHA physical QA gate; RU risk-label fix not live | Explicit production deploy permission for immutable main (+ locale fix once merged) |
| AI-LIVE-24H | TECHNICAL / OBSERVE | 24h AI summary total=0; 7d llm_success_count=2, provider_configured=true | Strict 24h live-AI smoke | Quiet traffic window — not misconfigured provider; optional real explanation traffic to refresh 24h counter |
| EXT-003 | OWNER_APPROVAL_REQUIRED | Issue #4: signed legal artifact + checkbox fields incomplete (1/8) | Strict external closure | Attach signed legal review; confirm final Privacy/Terms URLs in evidence form |
| EXT-004 | OWNER_APPROVAL_REQUIRED | Issue #5: secrets inventory/rotation/access approvals incomplete (1/8) | Strict external closure | Attach governance approvals (do not invent signatures) |
| EXT-005 | OWNER_APPROVAL_REQUIRED | Issue #6: final store packet checkboxes incomplete (1/9) | Strict external closure | Confirm screenshot/copy/privacy/reviewer packet against candidate 347 |
| ANDROID-DEVICE | REAL_DEVICE_REQUIRED | No physical Android | Android ACTION/Health Connect/Play Billing rows | Connect device |
| #80 Play public | EXTERNAL_ACCESS_REQUIRED | Public Play storefront still not verified | Web `PUBLIC_CONFIRMED` CTA | Live storefront 200 before merge of draft #80 |
