# Restore / Apple ID password failures — root cause (2026-12-12)

## Symptom (owner)

During physical QA the device shows an Apple “sign in to your account” password sheet.
Entering the password fails in a loop (“try again” / authentication errors). Premium restore
and paid Action/Insights acceptance never complete.

## Root causes (confirmed)

1. **XCTest Automation Mode + `AppStore.sync()`**
   - HiAir restore calls `AppStore.sync()` when `Transaction.currentEntitlements` is empty.
   - That presents the **system** Apple ID authentication sheet.
   - While a UITest runner has enabled Automation Mode, iOS frequently **rejects or corrupts
     secure password entry** on that system sheet. This is not a HiAir text-field bug.
   - Autonomous agents repeatedly triggered restore UITests → owner kept hitting the broken sheet.

2. **Expired / cancelled Sandbox subscription**
   - Device evidence from TestFlight 307/308: Sandbox management showed a cancelled/expired
     subscription; server entitlement was free.
   - Even a successful Apple sign-in then returns **no active transactions** → honest
     `restore_nothing`. Restore cannot invent Premium. A **new Sandbox purchase** is required.

3. **Wrong Apple ID context**
   - TestFlight IAP uses the **Sandbox Apple ID** (Settings → App Store → Sandbox Account),
     not the personal iCloud Apple ID. Mixing them produces repeated auth failures.

4. **Previous UX gap**
   - Cancelled / hung Apple sheets could leave restore without a clear settled message, and
   - UITests waited up to 120s for an outcome that never arrived while the sheet was open.

## Fixes in build 1.2 (348)

| Change | Why |
|---|---|
| 90s timeout around `AppStore.sync()` | Re-enable Restore button; surface timeout copy |
| Map cancel / auth / timeout to dedicated errors | Honest UI instead of generic / hang |
| Pre-restore confirmation dialog | Warn: Sandbox ID, no UI tests, expired ≠ restore |
| Clearer RU/EN/ES/IT/FR copy | Operator guidance in-product |
| Physical restore UITests → `XCTSkip` | Stop agents from opening the Apple sheet under automation |
| Distinct a11y ids (`restore.nothing` / `cancelled`) | Honest automation signals without forcing sync |

## HITL acceptance (owner — once, outside UI tests)

1. Quit Xcode UI testing / ensure no `HiAirUITests-Runner` is driving the device.
2. Unlock iPhone. Settings → App Store → **Sandbox Account** → sign in with the Sandbox tester.
3. Open HiAir **from TestFlight** (build **348+**), keep the existing HiAir session.
4. Settings → Restore purchases → confirm dialog → complete Apple sheet with the **Sandbox** password.
5. Outcomes:
   - **Restored** → Premium active; re-check Action + Insights.
   - **Nothing found** → Sandbox sub expired → Paywall → buy monthly/yearly (Sandbox) once → verify Premium.
6. Do **not** run restore XCTests in parallel.

## Agent rule (permanent)

Never invoke restore UITests or tap Restore while Automation Mode is active.
Dashboard / catalog UITests remain allowed. Restore / purchase = HITL only.

## Not claimed

- Public App Store submission (still requires explicit owner publish instruction after TF acceptance).
- That build 347 on-device already has these UX strings (requires 348 install).
