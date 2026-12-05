# HIAIR-1202-01 — AIFS-COMPO / AirMPA research protocol (2026-12-05)

Canonical scope: HIAIR-RESEARCH-PROVIDERS-006 / HIAIR-RESEARCH-BIAS-005 / HIAIR-PRED-002.  
Status: **PROTOCOL_READY / BLOCKED_DATA** — no weights/data downloaded; Risk Engine unchanged; experiments OFF.

## Candidates

| Candidate | Source | Resolution / horizon | Access / license |
|---|---|---|---|
| ECMWF AIFS-COMPO | https://www.ecmwf.int/en/about/media-centre/news/2026/aifs-compo-ai-atmospheric-composition-forecasting (16 Oct 2026) | atmospheric composition; charts available; underlying data described as future | Charts ≠ dataset/API. **BLOCKED_DATA** for as-issued pairs |
| AirMPA | arXiv:2610.25797 v1 (19 Oct 2026); repo https://github.com/yhWang0712/AirMPA @ `47def8fc36f404a40468012228917d770819b8a3` | author-claimed 0.4° / 12h | Weights/Zarr not in Git; LICENSE path **UNVERIFIED** in prior planning read. Downloads require separate owner scope |

## Reuse (do not rewrite)

- `backend/app/services/forecast/validation.py` — as-issued pairs, issued/target/availability, temporal holdout, MAE/bias, missing/stale/leakage
- `backend/tests/test_forecast_validation.py`
- Current Open-Meteo / CAMS forecast path; deterministic `air_risk_engine` / `air_score`
- AdvMMN gate already `RESEARCH_CLOSED_NO_ADOPTION` (`docs/audit/ADVMMN_RESEARCH_GATE_2026-11-30.md`)

## Frozen evaluation rules (before any run)

1. Same station ID/type/QA, pollutant, units/averaging period, issued/available/valid times, lead time.
2. Chronological holdout: forecast issued before observation; no revised retrospective forecast as input.
3. Geographic/station holdout disjoint from training/selection; no post-hoc city cherry-pick.
4. PM mass, AQI index, and gas mixing ratios are not interchangeable without an explicit conversion rule.
5. 12h grid output must not be labeled as street/hourly observation.
6. Missing/null ≠ 0. Shared upstream CAMS does not count as two independent sources.
7. Metrics: MAE/RMSE/bias, coverage/missingness, extreme slices, uncertainty calibration, runtime/cost — all preregistered slices published.
8. Decision outcomes allowed: **NO_ADOPTION** / **WATCH** / **SHADOW_CANDIDATE** (OFF by default). No production provider switch from this protocol alone.

## Acquisition gate (owner)

- Licensed retrievable as-issued forecast fields + independent station observations for agreed Spanish/EU stations
- AirMPA weights/Zarr checksums + explicit license text
- Compute budget and offline environment approval

Until then: **no model run**, no scraped AIFS charts-as-forecast, no fabricated MAE.

## Negative fixtures required when data arrives

Unknown/mismatched station, timezone/valid-time mismatch, issue-after-target, availability-after-target, duplicate station-time, wrong units, missing/stale source, grid/time coverage holes.
