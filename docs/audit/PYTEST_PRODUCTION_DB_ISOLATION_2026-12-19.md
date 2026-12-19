# Pytest production DB isolation — 2026-12-19

## Incident

A local full backend pytest run loaded `backend/.env.local` and used the production Supabase pooler as `DATABASE_URL`. Six tests failed:

- five DB tests raised foreign-key errors against production schema
- one deploy-snippet test invoked `/usr/local/bin/python3` (x86_64) on this arm64 Mac

Backend CI on `main` remained green because GitHub Actions uses isolated localhost Postgres and does not load `.env.local`.

## Readback after the failed local run

- `schema_migrations` still 32/32; no migration applied on 2026-12-19
- leftover `users` rows with `@example.test` / `test-only`: 0
- production API stayed at `96d31a89`

## Fix

- pytest sets `HIAIR_TESTING=1` and does not load `.env.local`
- pytest and `scripts/run_backend_gate.py` refuse non-localhost `DATABASE_URL` unless `HIAIR_ALLOW_REMOTE_TEST_DATABASE=1`
- deploy SHA snippet tests prepend the current interpreter directory to `PATH`

Do not claim READY_FOR_RELEASE from this isolation fix.
