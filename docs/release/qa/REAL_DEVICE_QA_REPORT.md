# Current device certification — installed iOS 1.2.1 (350); public App Store 1.2 (347)

## Current release certification

Status: **BLOCKED**

Partial unlocked-device evidence recorded 2026-12-05 and 2026-12-19; full matrix not PASS.

Production API readback (2026-12-28): `deploy_git_sha=fab427f6808acbb26c396470a60e319bfee00b4c`.  
Public App Store: **1.2 (347)** READY_FOR_SALE.  
Approved candidate: **1.2.1 (350)** VALID / PENDING_DEVELOPER_RELEASE / MANUAL.  
Physical iPhone 17 Pro UDID `[device-id-redacted]` app list on 2026-12-28: installed HiAir **1.2.1 / 350**. Launch observation was denied because the device was locked. Install readback is not matrix PASS.  
Android: last GitHub Internal receipt **305**; owner report **307** Alpha draft. Independent Play inventory unavailable. Physical Android: `adb devices` empty.  
Simulator/emulator evidence is recorded separately and is not physical certification.

Historical 2026-12-19 observation remains: unlocked launch of **1.2 / 347** showed a live Russian dashboard. That is one old observation, not current 350 certification.

Detailed 2026-12-05 matrix: `docs/execution/autonomous/PHYSICAL_QA_347_MATRIX_2026-12-05.md`  
Raw 2026-12-19 launch evidence: `.evidence/dec19-autonomous-2026-12-19/physical-347-observe/dashboard-launch.png`

Owner: release / mobile QA. Open issues: HIAIR-REL-001 incomplete rows; HIAIR-RESTORE-308 Apple Sandbox settlement on **350**; independent Play inventory; Play public page (#80). Do **not** invent PASS for Restore / Planner Action / paid Insights. Scenario: `docs/release/qa/PHYSICAL_ACCEPTANCE_350_307_2026-12-28.md`.

### iOS device matrix — current candidate 1.2.1 (350)

Install readback on 2026-12-28 is not matrix PASS. Historical 347 rows below are not current certification.

| Critical flow | Result | Evidence |
|---|---|---|
| install readback | **PARTIAL** | CoreDevice app list: HiAir 1.2.1 / 350 installed. Launch NOT RUN, device locked. |
| install/open app | **NOT RUN** | 350 launch observation blocked by lock |
| onboarding | **NOT RUN** | |
| login | **NOT RUN** | |
| logout | **NOT RUN** | |
| session restore | **NOT RUN** | HITL Sandbox restore remains outside XCTest |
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
| Store catalog (no purchase) | **NOT RUN** | |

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
