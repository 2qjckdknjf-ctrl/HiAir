# TEST_RESULTS — 2026-12-28

## PASS

- Independent ASC readback: public 1.2 (347) READY_FOR_SALE attached to build 347; candidate 1.2.1 (350) VALID / PENDING_DEVELOPER_RELEASE / MANUAL / IN_BETA_TESTING; build id `e2cd180b-7f21-4a69-8a68-42307cb8d504`
- iTunes lookup: HiAir version 1.2
- Live `/api/health`: `deploy_git_sha=fab427f6`, fingerprint `ff665c92`
- Physical iPhone CoreDevice app list: HiAir 1.2.1 / 350 installed
- PR #160 exact head `1be3607a`; required checks SUCCESS; PR remains OPEN
- Public Play storefront HTTP 404
- `bash mobile/ios/ci_scripts/test_ios_release_gates.sh` PASS
- Local Android `:app:testDebugUnitTest`: **160 passed, 0 failed/skipped**
- Local iOS HiAirTests on isolated simulator `HiAir 349 release QA isolated`: **301 passed, 0 failed/skipped**; runtime gate PASS
- Simulator results above are not physical QA

## FAIL / BLOCKED

- Physical iPhone launch observation 2026-12-28: device locked (`Unable to launch com.hiair.app because the device was not, or could not be, unlocked`)
- Independent Play highest-used versionCode inventory unavailable: no local Play service-account JSON; Play Console requires owner login
- Physical Android matrix: adb devices empty
- HITL Restore / purchase: not started
- EXT 4/8, 4/8, 7/9

## NOT_RUN

- Physical 350 / 307 acceptance matrix
- Manual App Store release of 1.2.1
- Any Play upload or production promotion
