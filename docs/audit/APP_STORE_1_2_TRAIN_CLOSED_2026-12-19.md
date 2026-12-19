# App Store 1.2 train closed — 2026-12-19

## Evidence

- iTunes lookup `id=6773610034`: live version **1.2**, `currentVersionReleaseDate=2026-11-30T18:18:03Z`
- ASC `appStoreVersions`: iOS **1.2 READY_FOR_SALE**
- Latest TestFlight build still **347** VALID (uploaded 2026-11-30)
- Xcode Cloud run 347 (2026-12-12, SHA `b5c88988`) **FAILED**: bundle version not higher than previously uploaded
- Local upload of signed 1.2 (348) IPA **FAILED**:
  - ITMS-90186 train `1.2` closed for new build submissions
  - ITMS-90062 `CFBundleShortVersionString [1.2]` must be higher than previously approved `1.2`

## Consequence

Restore Apple-auth hardening from PR #137 cannot ship as 1.2 (348). Next iOS train is **1.2.1 (349)**.

Public App Store submission of 1.2.1 remains `OWNER_VERIFICATION_REQUIRED` after TestFlight + HITL restore.
