# Dependabot triage — 2026-12-07

## Merged this session

| PR | Change | Notes |
|---|---|---|
| #110 | `r0adkll/upload-google-play` 1.1.3 → 1.1.5 | Patch; CI green |
| #111 | `android-actions/setup-android` 3 → 4 | CI green |
| #114 | `docker/setup-buildx-action` 3 → 4 | CI green |
| #115 | `actions/setup-python` 5 → 7 | CI green |
| #126 | `cryptography` 50.0.2 → 51.0.0 | Local Apple verifier + entitlements tests PASS with pyOpenSSL 26.5.1 |

## HOLD

| PR | Reason |
|---|---|
| #120 `androidx.browser` 1.10.0 | Requires AGP **8.9.1+**; current AGP 8.5.2 fails `checkDebugAarMetadata` |
| #113 kotlinx-coroutines 1.11.0 | Pulls Kotlin metadata 2.2; compiler is 1.9.24 |
| #116 material 1.14.0 | Pulls androidx.core 1.16.0 which requires AGP **8.6.0+**; current AGP 8.5.2 |
| #117 play-services-location 21.4.0 | Kotlin metadata 2.3 vs compiler 1.9.24 |
| #118 billing 9.1.0 | Major Play Billing API — needs dedicated migration |
| #119 health-connect alpha | Alpha channel — not for release train; android-build currently FAIL |
| #127 `@cloudflare/containers` 0.0.28 → 0.3.7 | Large jump; validate CI passed but deploy skipped — hold for controlled staging/prod container smoke |

## Merged later

| PR | Change |
|---|---|
| #133 / #138 | Safe action bumps |
| #112 | `actions/checkout` 4 → 7 |
| #109 | `actions/setup-node` 4 → 7 |

## Device / release

Physical iPhone `00008150-…` connected, still on 1.2 (347); Play public still 404; EXT still 4/8,4/8,7/9.
