#!/usr/bin/env bash
set -euo pipefail

ENVIRONMENT="${1:-staging}"
BACKEND_ROOT="$(cd "$(dirname "$0")/../../backend" && pwd)"
if [[ -x "${BACKEND_ROOT}/.venv/bin/python" ]]; then
  PYTHON_BIN="${PYTHON_BIN:-${BACKEND_ROOT}/.venv/bin/python}"
else
  PYTHON_BIN="${PYTHON_BIN:-python3}"
fi

if [[ "${DATABASE_URL:-}" == *"localhost"* || "${DATABASE_URL:-}" == *"127.0.0.1"* ]]; then
  export HIAIR_SMOKE_LEGACY_AUTH="${HIAIR_SMOKE_LEGACY_AUTH:-true}"
fi

export RETENTION_NOTIFICATION_DELIVERY_ATTEMPTS_DAYS="${RETENTION_NOTIFICATION_DELIVERY_ATTEMPTS_DAYS:-90}"
export RETENTION_NOTIFICATION_EVENTS_DAYS="${RETENTION_NOTIFICATION_EVENTS_DAYS:-180}"
export RETENTION_SUBSCRIPTION_WEBHOOK_EVENTS_DAYS="${RETENTION_SUBSCRIPTION_WEBHOOK_EVENTS_DAYS:-180}"
export RETENTION_SECRET_ROTATION_EVENTS_DAYS="${RETENTION_SECRET_ROTATION_EVENTS_DAYS:-365}"

export APP_ENV="${APP_ENV:-${ENVIRONMENT}}"

echo "[deploy] environment=${ENVIRONMENT} app_env=${APP_ENV}"
"${PYTHON_BIN}" backend/scripts/check_env_security.py --strict
"${PYTHON_BIN}" backend/scripts/init_db.py

# Never run stub/mock DB smoke against protected DATABASE_URL — that would persist
# synthetic sample/premium rows into production/staging. Post-deploy live smoke is authoritative.
if [[ "${ENVIRONMENT}" == "production" || "${ENVIRONMENT}" == "staging" || "${APP_ENV}" == "production" || "${APP_ENV}" == "staging" ]]; then
  echo "[deploy] skipping stub DB smoke against protected environment; rely on post-deploy live smoke"
else
  echo "[deploy] DB smoke (non-protected)"
  "${PYTHON_BIN}" backend/scripts/smoke_db_flow.py
fi

echo "[deploy] AI connection observability"
"${PYTHON_BIN}" backend/scripts/check_ai_connection.py --skip-if-unconfigured

if [[ -n "${OPENAI_API_KEY:-}" ]]; then
  echo "[deploy] live LLM persistence gate"
  if "${PYTHON_BIN}" backend/scripts/seed_ai_live_probe.py; then
    "${PYTHON_BIN}" backend/scripts/check_ai_connection.py --require-live
  else
    probe_status=$?
    if [[ "${probe_status}" -eq 3 ]]; then
      # Only the probe's explicit empty-profile result permits bootstrap.
      echo "[deploy] no profiles; live LLM persistence not verified (bootstrap only)"
    else
      echo "[deploy] live LLM probe failed (exit ${probe_status}); deployment stopped" >&2
      exit "${probe_status}"
    fi
  fi
fi

if [[ -n "${HIAIR_DEPLOY_COMMAND:-}" ]]; then
  echo "[deploy] executing custom deploy command"
  bash -lc "${HIAIR_DEPLOY_COMMAND}"
else
  echo "[deploy] HIAIR_DEPLOY_COMMAND is not set; running in verification-only mode"
fi
