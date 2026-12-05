# CORE-1202-01 — Host / toolchain inventory (2026-12-05)

Alias of HIAIR-SEC-000 / HIAIR-ASSURE-003 applicability check. No secret values printed.

## Surfaces inspected

| Surface | Version / state | Verdict |
|---|---|---|
| macOS host | Darwin 27.2.0 arm64 | inspected |
| Docker Sandboxes CLI (`docker-sbx` / `sbx`) | not found | **not applicable on inspected surface** (CVE-2026-136998 Sandboxes ≥0.43,<0.55 does not apply without Sandboxes) |
| Docker Engine / Desktop CLI | `/usr/local/bin/docker` present but **bad CPU type** (x86_64 on arm64) | unavailable / not runnable here; Engine ≠ Sandboxes |
| Colima | `/usr/local/bin/colima` bad CPU type | unavailable |
| Application Dockerfile / Cloudflare Containers | existing product infra | not treated as agent Sandboxes |
| `@cloudflare/containers` | `0.0.28` in `infra/cloudflare/hiair-api/package-lock.json` | pinned; Dependabot npm directory coverage added this pass |
| pip Dependabot | `/backend` weekly | present |
| github-actions Dependabot | `/` weekly | present |
| gradle Dependabot | `/mobile/android` weekly | present |
| Agent kit / MCP secret-binding path in HiAir product tree | no production secret-bearing kit runner found in-repo | **N/A** — synthetic kit recipient negatives not constructed |

## CVE-2026-136998

Official Docker announcement: Sandboxes ≥0.43,<0.55 affected; fixed 0.55. This host has no Sandboxes CLI. Verdict: **confirmed unaffected / not applicable** for Sandboxes on this Mac. Do not rotate all credentials from this finding alone.

## Residual actions

1. If a CI/runner later installs Docker Sandboxes, pin ≥0.55 and re-check secret binding recipient/digest before secret-bearing kit jobs.
2. Prefer arm64 Docker tooling if Engine inventory is required on this Mac (current CLI is non-executable x86_64).
3. Owner-scoped production secret governance remains EXT-004 (signatures not invented here).

## Evidence

- `.evidence/dec5-autonomous-2026-12-05/06-core-1202-host-inventory.txt`
- Dependabot patch: `.github/dependabot.yml` + `backend/tests/test_dependabot_config.py`
