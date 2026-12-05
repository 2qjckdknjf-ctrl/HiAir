# TEST_RESULTS — 2026-12-05

Interpreter: `/Users/alex/Projects/HIAir-main/.tools/py/bin/python3` (CPython 3.12 arm64 venv, gitignored)

## PASS (backend targeted)

```text
PYTHONPATH=backend pytest \
  tests/test_ai_explanation_guardrails.py \
  tests/test_dependabot_config.py \
  tests/test_recommendation_evidence_contract.py \
  -q --no-cov
```

Also earlier this session: activity_plan_ranking, forecast_validation, secret_redaction, risk_engine_differential_replay — PASS.

Evidence: `.evidence/dec5-autonomous-2026-12-05/10-locale-pred-tests.log`, `13c-pytest-targeted.txt`, `14-risk-differential.txt`.

## PASS / FAIL (physical installed 347)

| Suite | Result | Bundle |
|---|---|---|
| Dashboard (2 tests) | **PASS** | `physical-347/04-dashboard.xcresult` |
| Catalog (no purchase) | **PASS** | `physical-347/06-restore-catalog.xcresult` |
| Restore settles | **FAIL** | same — Apple auth / no final outcome |
| Planner Action + calendar | **FAIL** | `physical-347/08-action-insights.xcresult` |
| Insights &lt;8s | **FAIL** | `physical-347/09b-insights.xcresult` |

Matrix write-up: `docs/execution/autonomous/PHYSICAL_QA_347_MATRIX_2026-12-05.md`

## NOT_RUN

- Full backend suite / coverage gate
- iOS unit suite re-run
- Production deploy / ASC private build API probe
- Premium-gated Action/Insights re-run after owner restore

## FAIL / expected

- `post_deploy_api_smoke.py --require-live-ai` — `llm_success_count=0`
- EXT evidence-completeness / closure-readiness — owner placeholders remain
