# Physical acceptance scenario — iOS 1.2.1 (348) and Android 1.2.0 (305)

Status: **NOT RUN**

No physical device was available for this scenario on 2026-12-26. Do not mark any row PASS without a connected device, installed candidate readback, and recorded evidence.

This document does not authorize App Review, Play production promotion, a real purchase by an agent, or legal-text changes.

## Preconditions

- iPhone 17 Pro UDID `00008150-001E4C911100C01C` unlocked and reachable over CoreDevice.
- Physical Android visible to `adb devices`.
- No `HiAirUITests-Runner` / XCTest Automation Mode during Restore or purchase.
- iOS candidate: TestFlight **1.2.1 (348)**, ASC id `a059f23f-18a9-4482-add8-3f4b31783eaa`. Do not sideload a local 1.2 (348) IPA.
- Android candidate: Play Internal **1.2.0 (305)** from run `51931495258`, source `fab427f6808acbb26c396470a60e319bfee00b4c`, AAB sha256 `dac345c693839a4fb52c1d788791f22effcc36488bbeefd5341133128544c169`.
- Do not re-upload versionCode 305. Do not promote 305 to Production while closed testing is below 12 opted-in testers for 14 consecutive days.

## iOS 348 — owner / device steps

1. Read the currently installed HiAir version. Last observation was **1.2 (347)**; 2026-12-26 the phone was unavailable.
2. Update from TestFlight to **1.2.1 (348)** and keep app data.
3. Re-read installed version/build and confirm **1.2.1 / 348**.
4. Launch without XCTest. Confirm Dashboard shows live or honestly labeled cached data, not mock/sample production data.
5. Confirm login/session refresh/logout on 348.
6. Confirm Planner, Insights, Symptoms, Settings, Terms, Privacy.
7. HITL Restore, outside XCTest:
   1. Settings → App Store → Sandbox Account → Sandbox tester.
   2. Open HiAir from TestFlight, keep the existing session.
   3. Settings → Restore purchases → confirm → Sandbox password on the system sheet.
   4. Record one honest outcome: restored / nothing found / cancelled / timeout.
   5. If nothing found because the Sandbox subscription expired, the owner may buy monthly or yearly once in Sandbox. An agent must not start that purchase.
8. After Premium is actually active, check Action and paid Insights.
9. Confirm privacy export/delete only with the owner account plan; do not invent remote-delete PASS.

## Android 305 — owner / device steps

1. Join Play Internal testing for `com.hiair` and install **1.2.0 (305)**.
2. Read `versionName` / `versionCode` from the installed package and confirm **1.2.0 / 305**.
3. Confirm the release build talks to `https://api.hiair.io`.
4. Validate login / Google OAuth / session refresh / logout.
5. Validate notification permission on Android 13+.
6. Validate Health Connect Continue pre-prompt; denial must leave the app usable.
7. Confirm Dashboard, Planner, Insights, Symptoms, Settings Restore / Manage subscription / Terms / Privacy.
8. License-tester purchase is owner-only. An agent must not start a real Play purchase.
9. Record Internal install evidence separately from public storefront status. Public Play remains 404 until the closed-test and production-access gates are actually met.

## Evidence rules

- Record device model, OS, installed version/build, timestamp, and screenshot or package readback.
- One dashboard observation is not matrix PASS.
- Emulator screenshots are not physical certification.
- Leave Status **NOT RUN** or **BLOCKED** until every required row has device evidence.
