# HiAirPhysicalInstalled scheme — 2026-12-06

## Why

Release `build-for-testing` via the main `HiAir` scheme fails compiling `HiAirTests` with:

`Unable to resolve Swift module dependency to a compatible module: 'HiAir'`

(`@testable import HiAir` vs Release module interface).

## Fix

Shared scheme `HiAirPhysicalInstalled` (from `mobile/ios/project.yml`):

- Builds `HiAir` + `HiAirUITests` only
- Test/run config: **Release**
- Injects `HIAIR_RUN_PHYSICAL_QA=1`
- Skips fixture/simulator UITest classes (ProfileBootstrap, screenshots, etc.) so a bare scheme run cannot wipe the live session

Regenerate after `project.yml` edits:

```bash
/Users/alex/Projects/HIAir/.tools/xcodegen/bin/xcodegen --spec mobile/ios/project.yml --project mobile/ios
# or from mobile/ios: same binary `generate`
```

## Usage

Prefer UseDestinationArtifacts against installed TestFlight 347 when only validating installed app. Use this scheme when a Release UITest host rebuild is required without unit tests.
