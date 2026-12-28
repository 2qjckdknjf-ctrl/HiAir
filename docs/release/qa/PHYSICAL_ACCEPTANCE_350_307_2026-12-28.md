# Physical acceptance scenario — iOS 1.2.1 (350) and Android Alpha draft 307

Status: **NOT RUN**

Install readback is not acceptance. Simulator and emulator results are not physical QA.

## Current independently confirmed facts

- Public App Store: **1.2 (347)** READY_FOR_SALE.
- Approved candidate: **1.2.1 (350)** VALID, `PENDING_DEVELOPER_RELEASE`, manual release.
- Physical iPhone `[device-id-redacted]` app list: HiAir **1.2.1 / 350** installed on 2026-12-28.
- Launch/UI observation on 2026-12-28: **NOT RUN**, device locked.
- Public Play: HTTP **404**.
- Independent Play highest-used versionCode: **unavailable**.
- Owner report: Android **307** Alpha draft, **305** Internal. Not independently re-read in Play Console.

## Simulator / emulator boundary

| Surface | What it can prove | What it cannot prove |
|---|---|---|
| iOS Simulator | Compile, unit tests, some UI layout | TestFlight install, StoreKit Sandbox settlement, HealthKit device permission, physical matrix |
| Android emulator | Compile, unit tests, emulator screenshots | Play install of 307, Health Connect device flow, Play Billing, physical matrix |

Emulator store screenshots from 2026-12-19 remain emulator evidence only.

## iOS 350 — physical steps

1. Unlock the paired iPhone. Confirm installed HiAir is **1.2.1 / 350**.
2. Keep app data. Do not sideload a local 349 IPA as a substitute.
3. Launch without XCTest. Confirm Dashboard live or honestly cached data.
4. Login / session refresh / logout.
5. Planner, Insights, Symptoms, Settings, Terms, Privacy.
6. HITL Restore outside XCTest with Sandbox Apple ID. Agent must not start a purchase.
7. After Premium is actually active, check Action and paid Insights.

## Android 307 — physical steps

1. Connect a physical Android device visible to `adb devices`.
2. Install the owner-reported Alpha draft **307** from Play, not a local debug APK.
3. Confirm installed `versionName` / `versionCode`. If the installed code is not 307, stop and re-inventory.
4. Confirm release API `https://api.hiair.io`.
5. Login / Google OAuth / refresh / logout, notifications, Health Connect Continue, Settings Restore / Terms / Privacy.
6. License-tester purchase is owner-only.

## Evidence rules

- Record device, OS, installed version/build, timestamp, and readback.
- One dashboard glance is not matrix PASS.
- Leave Status **NOT RUN** or **BLOCKED** until every required physical row has device evidence.
- Do not manually release 1.2.1, upload Android, or promote tracks from this scenario.
