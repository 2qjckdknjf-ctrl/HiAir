# Production legacy auth fail-closed — 2026-12-19

## Finding

Live `https://api.hiair.io` accepted legacy password routes and mapped invalid bearer tokens to the legacy detail `Invalid or expired token`, while valid Supabase ES256 tokens still succeeded.

Cause: historical Cloudflare secret `HIAIR_AUTH_LEGACY_ENABLED=true` survived later deploys because GitHub production env had no such secret and `wrangler secret bulk` does not delete omitted keys. The post-deploy `profiles-create` 401 flake was the same fallback: a transient Supabase verify miss became a legacy decode failure.

## Fix

PR #141 (`66c2a5be`):

- Protected environments refuse legacy JWT fallback and legacy password endpoints.
- Production deploy always writes `HIAIR_AUTH_LEGACY_ENABLED=false` and `ALLOW_LEGACY_USER_HEADER_AUTH=false`.
- Worker forces those flags off before container start.
- Feature-surface smoke retries brief post-deploy 401s.

## Live verification after deploy 50426926138

- `/api/health` `deploy_git_sha=66c2a5bee0b68491f9a6b3a65284699b4ef49294`
- `POST /api/auth/signup` and `/login` → **410**
- Invalid bearer on `66c2a5be` still leaked decoder internals
- Follow-up PR #142 (`ba79f514`) deployed; live invalid bearer is exactly **Invalid Supabase token**
- Later deploys through PR #144 (`0be5fc9b`) kept the same fail-closed auth contract
- `post_deploy_api_smoke.py --require-live-ai --expect-sha 0be5fc9b…` → **PASS** on retry (`llm_success_count=9`)
- `smoke_feature_surfaces_prod.py` → **PASS**

Not claimed: physical 1.2.1 install, HITL restore, EXT signatures, Android, Play 200, public App Review.
