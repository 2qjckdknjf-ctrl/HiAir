# EVIDENCE_INDEX — 2026-12-19

## Live production

- `/api/health` `deploy_git_sha=66c2a5bee0b68491f9a6b3a65284699b4ef49294`
- Backend Deploy Production `50426926138` PASS
- `post_deploy_api_smoke.py --require-live-ai` PASS, `llm_success_count=4`
- `smoke_feature_surfaces_prod.py` PASS
- Auth probes: signup/login 410; invalid bearer 401 with decoder leak on live `66c2a5be`

## Store / device

- App Store lookup: HiAir 1.2 READY_FOR_SALE (2026-11-30)
- ASC build `a059f23f-18a9-4482-add8-3f4b31783eaa` 348 VALID / READY_FOR_BETA_TESTING
- Physical iPhone `00008150-001E4C911100C01C` connected, installed 1.2 (347)
- Play `com.hiair` HTTP 404
- adb: no device

## Docs

- `docs/audit/PROD_LEGACY_AUTH_FAIL_CLOSED_2026-12-19.md`
- `docs/release/RELEASE_MANIFEST_348_2026-12-19.json`
- `docs/audit/RESTORE_APPLE_AUTH_ROOT_CAUSE_2026-12-12.md`
- `docs/execution/autonomous/HANDOFF.md`
