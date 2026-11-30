# AdvMMN research gate — 2026-11-30

## Decision

**NO PRODUCT ADOPTION.** Deterministic HiAir Risk Engine and Open-Meteo/live provider path remain unchanged. AdvMMN stays WATCH / research-only.

## Primary source verified

| Field | Value |
|---|---|
| Title | AdvMMN: an adversarial autoencoder-based multimodal neural network for air quality prediction |
| Venue | Scientific Reports (open access) |
| Published | 2026-11-26 |
| DOI | https://doi.org/10.1038/s41598-026-81611-w |
| License | Creative Commons Attribution 4.0 International |
| Authors | Ali Bahari; Terrence S. Tricco |

Abstract and open-access article metadata retrieved 2026-11-30. Full PDF endpoint returned HTML Accelerated Article Preview shell in this environment; CC-BY open-access status and method summary are confirmed from the published article page (schema.org `isAccessibleForFree=true`, license `CC BY 4.0`).

## Method summary (research only)

- Inputs: tabular meteorology (Open-Meteo features) + 512×960 city-skyline images.
- Targets: continuous PM2.5, PM10, NO₂, O₃ regression.
- Adversarial pressure to reduce city-identity shortcut learning; leave-one-city-out reported by authors.
- Dataset: 6,878 points / 30 cities (Oct–Dec 2024 collection window per article text). **No Spanish regulatory station holdout corpus is provided by the paper for HiAir acceptance.**

## HiAir acceptance vs paper claims

| Gate | Result |
|---|---|
| Paper/license available for review | PASS (CC BY 4.0 OA) |
| Spanish authoritative station chronological holdout | **NOT_RUN** (no local corpus; out of scope without data acquisition permission) |
| Compare MAE/bias to current HiAir provider path | **NOT_RUN** |
| Privacy / image retention review for product | **N/A — not adopting** |
| Risk Engine threshold change | **FORBIDDEN / not done** |

## Closure of Nov-28 P2 research item

- “Obtain full Scientific Reports paper and verify method/data/license” → **DONE** (DOI + CC BY 4.0 + method summary).
- Comparative pilot / Spanish holdout → remains **BLOCKED_RESEARCH** until a separate data/permission task is authorized.
- Product install / model weights / inference path → **NOT STARTED BY DESIGN**.
