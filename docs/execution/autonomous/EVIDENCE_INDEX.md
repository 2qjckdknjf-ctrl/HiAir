# EVIDENCE_INDEX — 2026-12-19

## Live production

- `/api/health` `deploy_git_sha=ba79f514fe1457883fa588d4c807e35163191d06`
- `/api/health` `app_source_sha256=ab26f74f5c4d19c54efcd1080d19d98092dfef70db5868518f85cb9c5839055e`
- Backend Deploy Production `50428527372` PASS
- hiair-api-cloudflare `50428527325` PASS
- `post_deploy_api_smoke.py --require-live-ai` PASS, `llm_success_count=5`
- `smoke_feature_surfaces_prod.py` PASS on retry
- Auth probes: signup/login 410; invalid bearer exactly Invalid Supabase token

## Store / device

- App Store page: HiAir 1.2 (Nov 30), `https://apps.apple.com/app/id6773610034`
- ASC build `a059f23f-18a9-4482-add8-3f4b31783eaa` 348 VALID / READY_FOR_BETA_TESTING
- Physical iPhone `00008150-001E4C911100C01C` connected and unlocked, installed 1.2 (347)
- Play `com.hiair` HTTP 404
- adb: no device

## Docs

- `docs/audit/PROD_LEGACY_AUTH_FAIL_CLOSED_2026-12-19.md`
- `docs/release/RELEASE_MANIFEST_348_2026-12-19.json`
- `docs/audit/RESTORE_APPLE_AUTH_ROOT_CAUSE_2026-12-12.md`
- `docs/execution/autonomous/HANDOFF.md`
