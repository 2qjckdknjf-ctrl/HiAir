# Current device certification — build 346

## Current release certification

Status: **BLOCKED**

Candidate source: `origin/main` @ `1d1ec8f24affe4307c5b62ef71834bdaaffe0122` (PR #108 merged).  
App version: **1.2**. Build number: **346** (`mobile/ios/project.yml` `CURRENT_PROJECT_VERSION`).  
Production API readback: `deploy_git_sha=1d1ec8f2` (post-deploy smoke PASS with live AI on 2026-11-30).  
Physical iPhone 17 Pro UDID `00008150-001E4C911100C01C`: paired, **unavailable** (last connection 2026-11-30 05:24 local). Physical Android: unavailable.

Owner: release / mobile QA. Open issues: HIAIR-REL-001 physical matrix; HIAIR-RESTORE-308 TestFlight restore acceptance; Play public page (#80).

### iOS device matrix

| Critical flow | Result | Evidence |
|---|---|---|
| install/open app | **BLOCKED** | Physical device unavailable; no signed install readback on UDID |
| onboarding | **NOT RUN** | Requires physical/TestFlight session |
| login | **NOT RUN** | Requires physical/TestFlight session |
| logout | **NOT RUN** | Requires physical/TestFlight session |
| session restore | **NOT RUN** | HIAIR-RESTORE-308 still pending on-device |
| dashboard load | **NOT RUN** | Prior 307 PASS historical only; not re-run on 346 |
| planner load | **NOT RUN** | |
| symptom log create | **NOT RUN** | |
| insights load | **NOT RUN** | Prior 302 PASS historical only |
| morning briefing settings | **NOT RUN** | |
| notification permission | **NOT RUN** | |
| push token registration | **NOT RUN** | |
| privacy export | **NOT RUN** | |
| account delete | **NOT RUN** | |
| offline/poor network | **NOT RUN** | |
| RU localization | **NOT RUN** | |
| EN localization | **NOT RUN** | |

### Android device matrix

| Critical flow | Result | Evidence |
|---|---|---|
| install/open app | **BLOCKED** | Physical Android unavailable |
| onboarding | **NOT RUN** | |
| login | **NOT RUN** | |
| logout | **NOT RUN** | |
| session restore | **NOT RUN** | |
| dashboard load | **NOT RUN** | |
| planner load | **NOT RUN** | |
| symptom log create | **NOT RUN** | |
| insights load | **NOT RUN** | |
| morning briefing settings | **NOT RUN** | |
| notification permission | **NOT RUN** | |
| push token registration | **NOT RUN** | |
| privacy export | **NOT RUN** | |
| account delete | **NOT RUN** | |
| offline/poor network | **NOT RUN** | |
| RU localization | **NOT RUN** | |
| EN localization | **NOT RUN** | |

Hosted CI on merge head (not a substitute for physical certification): Backend/Android/iOS PASS on PR #108. Risk Engine thresholds unchanged.

---

## Historical context (not current certification)

Status: **PARTIAL — 302 primary Insights verified; full physical/store matrix remains partial**.

Signed iOS source `97bf114c9ff950f8774063097fa40b5f03e1cdf0`, PR88 merge/API `e826a9e482f72d78a746ab5a96dc72bc8df6d5cb`. iOS 1.2 (302): TestFlight VALID / IN_BETA_TESTING. Android 1.2.0 (302): Play Internal upload/edit commit SUCCESS. Website remains `48ed1a09`. See RELEASE_MANIFEST_302_2026-10-11.json.

| Scenario | Evidence/result |
|---|---|
| Backend regression | 498 tests / 76.52% coverage, protected CI 38142180313 PASS |
| iOS regression | 241 unit, protected CI 38142180329 PASS |
| Android regression | Required CI 38142180317 PASS; 128 unit/lint baseline |
| iOS packaging | Clean signed archive/export/hash; TestFlight 302 VALID / IN_BETA_TESTING |
| Physical installed candidate | Device readback 1.2 (302); explicit install preserves owner data |
| iPhone existing-session / live ACTION / calendar cancel | Previous 301 PASS, one UI test/zero skipped; `.evidence/action-physical-301-live.xcresult` |
| Monthly Sandbox purchase | 301: owner confirmed; StoreKit verified → backend HTTP 200 / active entitlement |
| Genuine Sandbox restore | Started on 301; completion unverified, owner asked to repeat on 302 |
| Primary paid Insights cellular latency | 302 post-activation PASS 5.44s; one executed/zero skipped/failed, `.evidence/perf-302-post-restore-insights.xcresult`. Earlier Premium-locked attempt preserved as failed, not counted as paid loading |
| Invalid initial purported 302 test | Actually launched installed 301; excluded from 302 certification. Runner now installs proven candidate and reads installed version before testing |
| Physical Android / Health Connect / Play Billing | Device unavailable, owner confirmed |
| Full consent/revoke/delete/account-switch/offline/language matrix | Not completed on current physical candidate; use isolated accounts |

Private logs/screenshots remain in `.evidence/`; no owner health values, coordinates, identifiers, receipts or credentials belong in this report. The runner verifies source tree, installed version, actual deployed app fingerprint and test counts. A dismissed spinner or paywall response does not certify successful paid data loading.

Previous 300/301 checkpoints are preserved in manifests and [historical QA](archive/REAL_DEVICE_QA_HISTORY_THROUGH_2026-10-11.md). Public App Store 1.1 (245) and internal delivery are separate states.
