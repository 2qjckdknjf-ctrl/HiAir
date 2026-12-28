# HANDOFF — continue autonomous HiAir development

## Current goal

Run physical acceptance of installed **1.2.1 (350)** and owner-reported Android Alpha draft **307**. Do not manually release 1.2.1, do not upload Android, and do not claim READY_FOR_RELEASE.

## Last confirmed results (2026-12-28)

- Independent ASC: public **1.2 (347)** READY_FOR_SALE; **1.2.1 (350)** VALID / PENDING_DEVELOPER_RELEASE / MANUAL
- Physical iPhone app list: installed **1.2.1 (350)**; launch observation NOT RUN because the device was locked
- Production API `fab427f6808acbb26c396470a60e319bfee00b4c`; fingerprint `ff665c92`
- PR #160 OPEN at exact `1be3607a4059f21ea948501f8808cb4f154ae5a6`; not merged
- Public Play HTTP 404
- Independent Play highest-used inventory unavailable; next Android candidate not named; do not hardcode 306
- Owner report: Android **307** Alpha draft, **305** Internal
- Simulator/emulator evidence is not physical QA
- EXT 4/8, 4/8, 7/9; evidence INCOMPLETE

## Next

1. Unlock iPhone and execute `docs/release/qa/PHYSICAL_ACCEPTANCE_350_307_2026-12-28.md`
2. HITL restore/purchase on 350 outside XCTest
3. Fresh independent Play inventory before any next versionCode
4. Physical Android 307 on a connected device
5. Owner manual release of 1.2.1 (350) only after explicit instruction

## Do not

- Run restore XCTests / enter Apple password while Automation Mode is on
- Invent PASS / forge EXT signatures
- Treat simulator evidence as physical QA
- Hardcode Android candidate 306
- Re-upload Play artifacts
- Merge PR #160, deploy, or submit stores without explicit owner instruction
- Sideload a local 349 IPA as a substitute for installed 350
