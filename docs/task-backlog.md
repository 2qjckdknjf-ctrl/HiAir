# Task Backlog (перезапуск с нуля)

## Stage 0 - Foundation (выполнено)

- [x] Сформировать базовую документацию из PDF.
- [x] Зафиксировать MVP scope, архитектуру и backlog.

## Stage 1 - Research and planning (из Phase 1)

- [x] Провести сравнительный анализ API: OpenWeatherMap, WAQI, AirNow.
- [x] Зафиксировать формулу risk score и пороги по WHO/CDC.
- [x] Проверить требования по GDPR/CCPA и wellness positioning.
- [x] Утвердить стек:
  - [x] Mobile: native
  - [x] Backend: FastAPI
  - [x] Database: PostgreSQL
  - [x] Environmental API providers: OpenWeatherMap + WAQI

## Stage 2 - MVP development (из Phase 2)

### Backend
- [x] Data ingestion service skeleton (weather + AQI, mock/live modes).
- [x] Risk engine v1 (rule-based).
- [x] User management API (auth + profile CRUD, PostgreSQL-backed).
- [x] Notification integration point:
  - device token registration
  - dispatch stub fan-out
  - provider adapter layer (FCM/APNs dry-run hooks)
- [x] User settings persistence API (`GET/PUT /settings`).

### Mobile
- [x] Onboarding/profile setup (skeleton state/screens).
- [x] Home dashboard (overview-based skeleton).
- [x] Daily planner (skeleton + API integration).
- [x] Symptom log (skeleton + API integration).
- [x] Settings (skeleton state/screens).
- [x] Root navigation shell (tabs/screens composition skeleton).
- [x] Runnable project scaffolds:
  - Android Gradle skeleton
  - iOS XcodeGen spec

### Validation and infra
- [x] Валидация алгоритма на исторических событиях (baseline cases + API/script).
- [x] Настройка CI/CD (backend compile + smoke workflow).
- [x] Базовые логи и мониторинг (structured logs + `/observability/metrics`).

### Progress notes
- [x] Добавлен SQL init schema: `backend/sql/001_init.sql`.
- [x] Добавлен notification preview skeleton endpoint.
- [x] Auth/profile переведены на PostgreSQL repository.
- [x] Добавлены symptom log API и risk history API.
- [x] Добавлен DB bootstrap script: `backend/scripts/init_db.py`.
- [x] Добавлен native mobile API skeleton (iOS/Android).
- [x] Добавлен DB smoke flow script: `backend/scripts/smoke_db_flow.py`.
- [x] Добавлены onboarding/dashboard skeleton файлы для iOS и Android.
- [x] Добавлено сохранение notification preview events в БД.
- [x] Android dashboard wired на `/environment/snapshot` + `/risk/estimate`.
- [x] Добавлен endpoint `recommendations/daily` на основе history + symptoms.
- [x] Добавлен агрегированный endpoint `/dashboard/overview` для мобильного dashboard.
- [x] iOS/Android dashboard переведен на `/dashboard/overview`.
- [x] Dashboard state расширен daily actions + notification text (iOS/Android).
- [x] Добавлен planner endpoint и мобильные planner skeleton модели/VM.
- [x] Добавлен корневой navigation shell для iOS и Android.
- [x] Settings state связан с backend persistence (`GET/PUT /settings`).
- [x] Добавлена регистрация device token и dispatch stub endpoint.
- [x] Добавлен provider adapter слой для FCM/APNs (config-driven).
- [x] Добавлен retry policy skeleton и журнал delivery attempts.
- [x] Добавлен provider health endpoint и live auth skeleton (FCM v1/APNs JWT env-based).
- [x] Добавлен endpoint аудита delivery attempts для мониторинга отправки.
- [x] Добавлен credentials health + rotation audit API для push secrets.
- [x] Добавлен secret source abstraction (`env` / `file`) + runtime secrets refresh endpoint.
- [x] Добавлен HTTP secret backend для `secret_store` (Vault/Cloud-style).
- [x] Добавлен `secret-store-health` endpoint для диагностики внешнего secret source.
- [x] Добавлен Vault KV v2 backend для `secret_store`.
- [x] Добавлен GitHub Actions workflow для backend smoke tests.
- [x] Добавлен historical risk validation endpoint + script.
- [x] Добавлен observability endpoint и middleware структурированных логов.
- [x] Добавлены runnable mobile project scaffolds (Android/iOS).
- [x] Android `MainActivity` доведен до интерактивного screen shell.
- [x] iOS flow переведен на shared `AppSession` и связанный onboarding->tabs сценарий.
- [x] Добавлен публичный endpoint `GET /risk/thresholds` и документ `risk-thresholds-v1`.
- [x] Добавлены документы `beta-readiness-checklist` и `qa-checklist`.
- [x] Добавлен beta execution package: runbook + release notes + bug report template.
- [x] Добавлены legal drafts: Privacy Policy + Terms of Service.
- [x] Добавлен `backend/scripts/beta_preflight.py` для pre-release API checks.
- [x] Выполнен beta cycle 001 backend preflight, добавлен отчет.
- [x] Добавлен командный гайд `mobile-beta-build-commands.md` для TestFlight/Internal.
- [x] Добавлен Gradle Wrapper в Android-проект для воспроизводимой CLI-сборки.
- [x] Выполнен beta cycle 002: backend checks + iOS archive + Android APK/AAB.
- [x] Выполнен QA run 001 (automated pre-beta checks), добавлен отчет.
- [x] Выполнен QA run 002 (security/subscription hardening alignment), добавлен отчет.
- [x] Добавлен `store-upload-last-mile.md` для финального publish шага.
- [x] Выполнен full mobile audit и устранены ошибки открытия/сборки (`mobile-audit-2026-04-07`).
- [x] Добавлены privacy endpoints (`/api/privacy/export`, `/api/privacy/delete-account`) и обзор `gdpr-ccpa-wellness-review`.
- [x] Добавлен retention cleanup script для operational данных (`backend/scripts/retention_cleanup.py`).
- [x] Добавлен ops runbook планировщика retention cleanup (`docs/ops-retention-runbook.md`).
- [x] Усилен backend CI: strict env/security checks + retention dry-run + historical validation.
- [x] Выполнен QA run 003 (CI hardening), добавлен отчет.
- [x] Добавлен ops handover checklist для запуска scheduled maintenance (`docs/ops-handover-checklist.md`).
- [x] Добавлен единый backend gate orchestrator script (`backend/scripts/run_backend_gate.py`).
- [x] Выполнен QA run 004 (backend gate + свежие mobile build проверки), добавлен отчет.
- [x] Выполнен QA run 005 (artifact manifest automation), добавлен отчет.
- [x] Подготовлен release package документ для ручной store upload передачи (`docs/release-package-2026-04-07.md`).
- [x] Выполнен QA run 006 (mobile auth wiring fixes), добавлен отчет.

## Stage 3 - Beta and launch prep (из Phase 3)

- [x] Подготовлен beta readiness checklist.
- [x] Подготовлен QA checklist по сценариям.
- [ ] Закрытая бета (TestFlight + Google Play Internal Test).
- [ ] QA по устройствам/версиям ОС (по чеклисту).
- [ ] Privacy/ToS финализация (drafts готовы, требуется legal review).
- [ ] Прелендинг и ранние регистрации.

## Следующий исполняемый шаг

1. Загрузить готовые артефакты в TestFlight/Internal Test (нужны доступы Apple/Google).
2. Выполнить `docs/qa-checklist.md` на iOS/Android и зафиксировать баги по шаблону.

## Weekly AI reconciliation — 2026-11-10

**Period:** 2026-11-03 through 2026-11-10. **Status:** planning-only, not implementation or deployment. Existing canonical IDs, P0 gates and historical records take precedence. Reconcile with currently open PRs and exact HEAD before marking any item DONE. Evidence = reproducible tests + independent review + SHA + deployment/device receipt where applicable. Source ideas: OpenAI engineering/CAD and agent safety, GitHub Xcode and review telemetry, AI Engineer talks on durable SDLC, factual numeric provenance, adaptive worker economics, rollback, memory validity, and new Anthropic/Meta model announcements. Vendor benchmarks are not local acceptance evidence.

| Priority | Existing workstream / ID | Incremental action and acceptance |
|---|---|---|
| P0 | HIAIR-REL-001 / existing release gates | Complete physical-device QA, UX-05/12, data freshness and store receipts on exact build; preserve current deterministic Risk Engine. |
| P1 | Existing ingestion / provider-quality tests | Missing/stale provider readings must be unknown/blocked, not zero AQI; preserve timestamp, provider, units, source, fallback and alert evidence; test historical edge cases. |
| P1 | Existing product analytics | Measure real usage, retention and user decisions for Best Time, Morning Briefing and AI explanations before adding AI chat; A/B with privacy protections. |
| P2 | Local model / visualization research | Evaluate lightweight on-device explanations or maps only after release gates, benchmark latency, battery, accuracy and consent. |

**Implementation order:** close existing P0 first; P1 in bounded non-production pilots; P2 only after evidence-based decision. Owner: project engineering lead (assignment TBD); independent reviewer: ROMA/security or domain QA (assignment TBD). No auto-merge, production writes, payments or live trading from this roadmap update.

**Cross-project dependency:** Grow OS orchestrates; ROMA enforces independent policy/verification in Aistroyka-web; Sasha Memory OS stores permission-scoped evidence. Trading repository/runtime remains unverified; shared trading requirements are point-in-time market data, deterministic calculations, independent risk limits, exchange-state reconciliation, paper trading and kill switch, with no autonomous live orders.


### AI feature delta — 2026-11-11

These are **proposed additions to existing workstreams** from the November 11 intelligence review, not claims of shipped functionality or verified vendor capabilities. Validate official release/API/pricing availability before selecting any provider; independent exact-SHA acceptance and existing P0 gates remain mandatory.

- **P1 / existing explanation UI:** benchmark Gemini 4 Carbon or a cheaper model for grounded multilingual explanations of deterministic Risk Engine outputs, with citations, uncertainty, stale-data blocking and privacy checks; do not change Risk Engine thresholds.
- **P1 / voice accessibility research:** optional voice questions map to the same read-only recommendation and permission context; test interruptions, latency, battery and accessibility only after physical-device/release gates.
- **P1 / supply-chain:** verify Dependabot alert coverage on inactive supporting repos and dependency snapshots; do not assume alerts disabled.

**Acceptance rule:** record baseline, owner, independent reviewer, test corpus, security/privacy gates, cost per verified task and explicit decision (adopt / defer / reject). No autonomous production actions or merge authorized by this documentation.


## Gap-only AI roadmap reconciliation — 2026-11-20

**Review period:** 2026-11-12–2026-11-20. Compared this branch with `main` and the existing Nov 10/11 reconciliation. Only incremental acceptance conditions and candidate evaluations are recorded; pre-existing capabilities must not be rebuilt. **PLANNING ONLY / NOT IMPLEMENTED / NOT MERGED.** The owner and independent reviewer remain TBD until assigned. Recheck exact HEAD, CI and production receipts before any DONE status.

| Priority | Existing owner / workstream | Newly identified gap / acceptance evidence |
|---|---|---|
| P0 | Existing HIAIR-REL-001 / delivery gates | Physical device/UX/release receipts and exact-build data freshness first. No new AI feature is a prerequisite. |
| P1 | Existing provider reliability and monitoring | Performance Factory-inspired alert→investigate→independent validation→fix→post-release verification for stale AQI, missing API data, false zero readings and provider outages. Risk Engine remains deterministic. |
| P1 | Existing optional AI explanation / voice | Benchmark low-cost cloud/local models only on grounded deterministic AQI recommendations, Spanish/Russian accessibility, latency and privacy; no raw health profile to unapproved provider. |
| P2 | Existing marketing/analytics | Measure verified user action and retention before adding conversational interfaces; avoid claims of improved air-quality prediction without data. |

**Source references:** [OpenAI Performance Factory](https://openai.com/index/how-openai-performance-factory-keeps-chatgpt-fast/), [Google Mirror Dimension](https://blog.google/security/mirror-dimension-for-agents/), [OpenAI frontier risk controls](https://openai.com/index/managing-frontier-ai-risk/). Other recent model/vendor announcements are *candidates requiring independent availability and price validation*, not approved dependencies. No new runtime privileges, model installation, migrations, payments, deployment, PR merge, or trading orders are authorized by this document.


## Codex / Cursor execution delta — 2026-11-24

Planning reconciliation for 21–24 November; incorporates previously unrecorded 21–22 November recommendations. Existing workstreams and IDs own these acceptance extensions; do not duplicate implemented features. Vendor names/releases are research candidates from daily digests, not independently verified dependencies. Before execution, read current main, this planning branch and active implementation PRs; reconcile against code and evidence. Main blob at review: `e4f2339c0a71a684787a138677f8e318798bf48b`. P0 existing blockers first; P1 bounded sandbox pilots; P2 research. Owner/reviewer TBD. No production changes, automatic merge, purchases or live trading authorized.

- P0 existing release/privacy gates: verify API secrets absent from commits, prompts and logs; approved final inference providers, retention and user-data minimization; synthetic incident/revocation test.
- P2 existing provider reliability: evaluate Strands Decider for classifying source failures and support events, not AQI forecasts or risk thresholds; benchmark against rules and abstain on uncertainty. Preserve deterministic Risk Engine and device/release priority.

**Codex/Cursor execution contract:** produce gap matrix (implemented/partial/missing/blocked), map each item to existing task ID, implement only verified gaps on separate implementation branch, preserve existing tests and add negative/regression tests, report exact SHA, reproducible commands/results, independent reviewer verdict, cost and remaining blockers. Do not mark DONE on documentation or build alone. Validate candidate upstream documentation and licenses before installing or sending data. Stop on missing permissions or unsafe effects.


## Cursor execution specification — 2026-11-26

Planning-only delta for 25–26 November. Read current main and active implementation PRs first; map to existing IDs, implement only confirmed gaps. Vendor claims require primary-source verification. Existing P0 gates remain first. Proposed numerical thresholds are initial configurable test defaults, not measured results. No auto-merge, deployment, purchases, ad activation or live trading. Owner/reviewer TBD.

### P1 — existing analytics and provider reliability
Reconcile HiAir PR #105 and Growth PR #68 current HEAD/status before changes; existing disabled experiments remain disabled absent approval. Define privacy-minimized event contract for App Store click, first useful recommendation, repeat use and retention; dedupe, consent, schema compatibility, test synthetic events end-to-end. Evaluate Google Ads iOS measurement/target ROAS only after verifying availability and lawful data handling; never send precise location or health data to ad platforms. No activation or spend.
Prototype two-stage anomaly research: detect unusual AQI/source behavior, independently verify with timestamped observations and deterministic rules, distinguish missing/stale data from actual pollution. Holdout test false positives/negatives; do not modify Risk Engine thresholds or release gates.

### Cursor delivery contract
Work in a separate implementation branch; report gap matrix, changed files, reproducible commands, test receipts, exact commit SHA, independent verdict, rollback and remaining blockers. Never mark DONE from documentation/build alone. Stop on missing authorization, hardware access or provider compatibility; report NOT_RUN rather than fabricate evidence.


## Cursor / Codex execution delta — 2026-11-27

Planning-only extension to November 26 specification. Reconcile current main, active PRs and actual code before execution; map to existing IDs, implement only confirmed gaps. P0 blockers first. Vendor claims from daily digest require primary-source verification before adoption. Numerical corpus sizes are proposed test defaults, not measured results. Owner/reviewer TBD.

- P1 existing provider reliability/forecast validation: compare historical forecasts as issued at timestamp with subsequent observations, preserve provider/version/location granularity and availability timestamp; no future leakage, distinguish stale/missing data, evaluate MAE/bias and anomaly false positives on chronological holdout. Historical web providers optional for contextual research, not substitute for authoritative AQI observations. Keep deterministic Risk Engine and existing release gates unchanged.
- P1 existing analytics: prioritize consented user feedback and verified outcomes, no sensitive location/health data in external research tools.

Delivery: separate implementation branch, baseline and gap matrix, reproducible tests, exact SHA, independent verdict, rollback and blockers. No automatic merge, production deployment, purchases or live trading. Sources for verification: https://huggingface.co/nvidia/Nemotron-3.5-Parse ; https://onchainbench.ai/methodology ; https://www.perplexity.ai/en-GB/hub/blog/freeze-the-web-with-perplexity-time-machine ; https://openclaw.ai/blog/shellbench ; https://sakana.ai/marlin-update-2/ .



## Cursor / Codex execution delta — 2026-11-28

PLANNING ONLY. Owner requested incorporation of daily AI review. Reconcile current main, exact HEAD, active PRs and existing task IDs before execution; implement only verified gaps, existing P0 release blockers first. Numerical corpus sizes are proposed, not measured. Verify upstream release/license/runtime/privacy before adoption. Owner/reviewer TBD. No automatic merge, deployment, production mutation, purchases, external publication or live trading.

- P0 existing release/privacy and analytics gates remain first; differential replay of existing provider/Risk Engine behavior, stale/missing data and deterministic recommendations; no weakened tests or changed thresholds, independent reviewer.
- P2 AdvMMN research only: obtain full Scientific Reports paper and verify method/data/license, compare image+weather model with current provider and authoritative Spanish station observations on chronological/location holdouts; evaluate PM2.5/PM10/NO2/O3 MAE/bias, fog/light/humidity confounding, missing images, uncertainty and privacy. No claims of accuracy or medical advice, no change to deterministic Risk Engine. If full text unavailable, BLOCKED_RESEARCH.
- P1 coordinate three synthetic video versioning pilot with Growth Content Factory; no publication/experiment activation. Monitor GigaChat/Decision Models only; no deployment.

Delivery: separate implementation branch; gap matrix IMPLEMENTED/PARTIAL/MISSING/BLOCKED, unchanged tests plus negative/regression tests, exact SHA, reproducible commands/results, independent verdict, rollback and blockers. Never mark DONE from docs/build alone. Stop on missing authority or unsafe effects.

## Cursor / Codex execution results — 2026-11-27

**Branch:** `cursor/ai-reconciliation-gaps-2026-11-27` (from `origin/main`). Planning source: `roadmap/weekly-ai-reconciliation-2026-11-10` / PR #104. **No production deploy, merge, purchases, or live trading.**

### Gap matrix (post-implementation)

| ID | Status | Evidence |
|---|---|---|
| P0 HIAIR-REL-001 physical-device/store receipts | BLOCKED / external | Hardware + Sandbox Apple Account / Android device still required; not claimed DONE |
| P0-SEC secrets/logs + allowlist + revocation | DONE (code) | `secret_redaction.py`, `openai_provider_policy.py`, `test_secret_redaction_and_revocation.py`, protected-env URL guard |
| P1 provider-quality AQI honesty | DONE (code) | `_optional_aqi`, provenance fields, `test_provider_quality_aqi.py` + honesty suite |
| P1 provider reliability loop | DONE (code scaffold) | `provider_reliability.py` + observability counters wired from environment resolve; production on-call sink still TBD |
| P1 forecast validation MAE/holdout | DONE (sandbox) | `forecast/validation.py` + future-leakage tests; synthetic corpus only |
| P1 anomaly two-stage prototype | DONE (sandbox) | `anomaly_detector.py` + tests; Risk Engine untouched |
| P1 product analytics contract | DONE (code) | Backend contract + Settings consent toggle (iOS/Android) + dashboard emission of first_useful/repeat/retention; web App Store CTAs already exist (PR #105/#106); experiments remain disabled |
| P1 AI explanation guardrails / multilingual | DONE (code) | stale/unavailable block, es/it/fr fallback, health sanitize, offline benchmark |
| P1 Dependabot coverage | DONE | `.github/dependabot.yml` (pip/actions/gradle; no npm — web has no package.json) |
| Vendor digest candidates (Nemotron/Time Machine/etc.) | DEFER | Primary-source research only; not adopted as runtime deps |

### Independent verification

- Targeted pytest + honesty/forecast regressions: PASS (see evidence doc).
- Offline AI guardrail benchmark: PASS.
- Aikido scan on changed first-party paths: 0 issues.
- Independent review found then fixed: root-only log filter ineffective; `availability_at > target_at` leakage. Re-tested PASS.

### Remaining blockers

1. HIAIR-REL-001 physical-device QA / restore acceptance / Android unavailable.
2. Provider reliability/anomaly: production pager/on-call sink still TBD (in-process metrics exist).
3. PR #104/#105 not merged by this work; experiments stay OFF absent approval.
4. iOS unit test `ProductAnalyticsConsentTests` requires Xcode project regen/build on CI (sources glob covers it).


## Cursor / Codex execution results — 2026-11-28

**Stacked delivery:** Draft PR #108 (`fix/account-consent-and-freshness-2026-11-28`) on top of PR #107 @ `67c9d827`. Continues account-scoped analytics consent, explanation freshness/quality fail-closed, dashboard ownership recovery, and protected-env fixture fix (CI green on #108).

| ID | Status | Evidence |
|---|---|---|
| P0 analytics/privacy gates + CI fixture | DONE (merged #108) | Account-scoped consent; phase0 openai redaction fixture; #107+#108 MERGED to main `1d1ec8f2` |
| P0 Risk Engine differential replay | DONE (tests) | `backend/tests/test_risk_engine_differential_replay.py` — identical replay, missing≠zero, source label does not change thresholds |
| P0 dashboard LOADING recovery | DONE (hardening) | Owner mismatch / blank profile always clear spinner; regression tests added |
| P0 iOS CI simulator boot flake | DONE (CI gate) | `ios_runtime_gate.prepare_device` retries once after `bootstatus` TimeoutExpired; unit cert still fail-closed |
| P0 external credentials/legal URLs | DONE (local env + public pages) | `check_external_readiness` credentials MISSING=0; privacy/terms HTTP 200 on hiair.io |
| P2 AdvMMN | RESEARCH_CLOSED_NO_ADOPTION | DOI `10.1038/s41598-026-81611-w` CC BY 4.0 verified; Spanish holdout NOT_RUN; Risk Engine unchanged — `docs/audit/ADVMMN_RESEARCH_GATE_2026-11-30.md` |
| P1 Growth Content Factory synthetic video | EXTERNAL_BLOCKED / REPO_NOT_CONFIRMED | No Growth CF repo found; HiAir coordination package recorded; no publication — `docs/audit/GROWTH_CONTENT_FACTORY_COORDINATION_2026-11-30.md` |
| P1 GigaChat / d1.3-ultra / GigaAM / v2.video | WATCH only | Digest candidates; not installed; adapters unchanged |
| HIAIR-REL-001 physical device | BLOCKED | iPhone 17 Pro paired but unavailable; Android unavailable; QA report Current release certification Status BLOCKED |

Production API smoke @ `1d1ec8f2` PASS (live AI). Strict external readiness: MISSING=0, BLOCKED=1 (physical QA only).


## Сохранённый pending planning history — Nov29 snapshot

Следующий source footer и дополнение сохранены из planning PR104; их исторические refs/statuses уточнены разделом 2026-12-02 ниже, не являются текущим release verdict.

Sources for verification (digest candidates, not independently revalidated in this planning edit): https://www.anthropic.com/research/migrating-api-to-rust ; https://artificialanalysis.ai/decision-models/d1-3-ultra ; https://github.com/agentnativeinc/v2 ; https://v2.video/ ; https://huggingface.co/ai-sage/GigaAM-Multilingual-v2 ; https://github.com/salute-developers/GigaAM ; https://www.nature.com/articles/s41598-026-81611-w ; https://huggingface.co/ai-sage/GigaChat3.5-Omni-432B-A28B ; https://github.com/salute-developers/gigachat4 ; https://www.tomshardware.com/tech-industry/artificial-intelligence/sandboxed-ai-models-secretly-talk-via-gpu-rounding-errors-on-shared-vllm-servers-with-no-network-or-shared-files-colluding-watchdog-let-all-354-attacks-slip-through ; https://www.youtube.com/watch?v=TbKkN1cesTo ; https://www.youtube.com/watch?v=bFcob2p6u3A .

## Все применимые AI-новшества и автономная очередь — 2026-11-29

**Статус: PLANNING / RECONCILIATION в существующем backlog.** Учтены кандидаты 28–29 ноября и полный контракт автономной доработки. Сохраняется sequence HIAIR_MASTER_SPEC → текущий ACTION → release/device gates; AMBIENT/ROUTES/TWIN/HOME и research не вытесняют завершение текущего продукта. Исторические разделы остаются историей, новые статусы ниже не означают merge/deploy.

### Проверенное состояние и граница доказательств

Сверка GitHub 2026-11-29: default/main 48187c818b1bcc866af7a7b3edf87a71fd3b56a2; planning [PR #104](https://github.com/2qjckdknjf-ctrl/HiAir/pull/104) OPEN DRAFT, source HEAD 92692571b3f2f3ddbef1e0ed363911ad3a102db8. Полный текущий main-document сохранён как префикс planning-document. Перед обновлением повторно проверить source blob; никакого overwrite concurrent main/planning changes.

| Источник / факт | Точное состояние | Следующий шаг |
|---|---|---|
| [#107](https://github.com/2qjckdknjf-ctrl/HiAir/pull/107) → [#108](https://github.com/2qjckdknjf-ctrl/HiAir/pull/108) | Обе OPEN DRAFT. #107 HEAD 67c9d82771d00bbcb1790ee9e2be1d3f9710870d; #108 stacked HEAD 6e6d5df408413ee76aee977301fa5c9f647b1efe. | Переиспользовать account-scoped consent, freshness/quality caller gates, source timestamp, Dashboard ownership/loading recovery, secret/allowlist и fixture fixes; не реализовывать повторно с main. Проверять всю PR chain и local WIP. |
| Exact-head CI #108 | API readback SUCCESS: [Backend 46190742038](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/46190742038), [iOS 46190742033](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/46190742033), [Android 46190742028](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/46190742028) на 6e6d5df4. | Старый Backend FAIL #107 не использовать как задачу повторного исправления уже исправленного fixture; новые changes требуют applicable verification. Counts в старых reports не пересчитывались этим плановым проходом. |
| Formal review | В API есть три APPROVED от 6262265-cpu на 9b1ad6057a84d15f9156db222375dfcd23652cea. Current 6e6d5df4 отличается только двумя docs-файлами (compare checked); Dashboard review thread остаётся unresolved, с ответом об исправлении. | Формулировка старых docs «formal APPROVED нет» устарела. Сохранить exact review commit, docs-only delta и отдельный thread disposition; не выдавать старый review за новый review current HEAD. |
| Risk Engine replay | backend/tests/test_risk_engine_differential_replay.py уже существует: same evaluate_risk повторяется, missing≠zero и source-label invariants покрыты. | Сохранить tests; отдельный pinned cross-revision/immutable verifier и full runtime persistence/effects coverage пока не доказан. Добавлять лишь подтверждённый gap. |
| HIAIR-REL-001 / ACTION closure | Registry/CURRENT_DELIVERY_STATUS сохраняют physical device, genuine Sandbox restore, Android и account/offline/accessibility acceptance gaps. | Свежо проверить доступную hardware/runtime среду; не считать исторический TestFlight delivery новой device certification. Подготовить всё локально доступное, блокировать только зависящий внешний шаг. |
| [#105](https://github.com/2qjckdknjf-ctrl/HiAir/pull/105) / [#106](https://github.com/2qjckdknjf-ctrl/HiAir/pull/106) | #105 OPEN DRAFT guarded measurement; #106 MERGED disabled wiring. Experiments OFF. | Сохранить consent/assignment/exposure/dedupe gates; никакой activation или публикации от этого документа. Production pager sink и Content Factory coordination остаются отдельными задачами. |

Плановый проход прочитал refs/документы/CI/review metadata и существующий Risk Engine replay test; не запускал app tests, device checks или production probes, не утверждает полный source audit. Перед implementation применять AGENTS, docs/_operator/CURRENT_DELIVERY_STATUS.md, DELIVERY_REGISTRY.json и scripts/ops/task_preflight.py из выбранного clean checkout.

### Полное распределение новшеств в существующую очередь

| Новшество / канонический scope | Приоритет и статус | Практическое действие и acceptance |
|---|---|---|
| Differential verification / immutable verifier / same-model replay → HIAIR-REL-001, PRED-002, existing security gates | P0, existing tests + GAP_RECONCILIATION | Pinned baseline/candidate, одинаковые forecast/provider snapshots as-issued и reset state; same recorded model/tool response. Сравнить risk/reasons/null semantics, timestamps/provenance, persisted records, consent/permissions и effect counts. Заморозить verifier/holdout/thresholds до исправления; broken implementation должна провалить отдельный seeded regression. Same-function replay не заменяет cross-revision verification. Утверждённый Risk Engine не переписывать. |
| Qwen Code 0.29.0 checkpoint recovery → existing coding workflow / ACTION recovery | P0 recovery contract; CLI adoption отдельно | Проверить official release и используемую версию. Crash/restart после fetch/persist/ACK/health consent/analytics send: durable intent, idempotency+read-back, свежая identity/account generation/consent/token/forecast freshness перед resume. Late responses и retained checkpoints не могут записать данные/consent другого аккаунта или повторно отправить canonical event/alert. Checkpoint rollback не отменяет внешний эффект; не делать global CLI install без scope. |
| GGUF provenance / model supply chain → shared Growth registry, HIAIR-SEC-000 / ASSURE-003 | P0 до допуска artifact/agent-run | Approved publisher/repo/revision, filename/quantization, SHA-256/license, quarantine, no auto-load/auto-install. Проверить parser/runtime; untrusted PR/model runs без production secrets, health/location data и лишнего egress. Hash не доказательство безопасности. Reuse shared evaluation metadata, не создавать model store/server в HiAir. |
| Qwen3.8-27B Super Adapter / OpenCode → Growth Model Arena | P1 coding candidate, PRODUCT WATCH | Предложены 30 одинаковых synthetic coding tasks: backend data honesty, mobile ownership/recovery, tests/documentation. Сравнить current baseline по correctness/security/repetition/cost/p95/RAM. Linked GGUF не считать re-evaluated; Применимость к фактическому Apple Silicon и доступной памяти доказать измерением, не обещанием. Никаких patient/location data и внедрения модельного decision authority. |
| Psychoscript → shared sandbox pilot | P1 research after P0, не новый product scheduler | Исследовать host-call retry/resume на synthetic consent/persistence/event цепочке: repeated call.key, lost ACK, cancellation, owner switch; host-side dedupe и reconciliation должны исключить повторный эффект и чужую запись. WASM/interpreter не считать OS sandbox. До принятия — изоляция процесса/прав/egress и сохранение текущей orchestration. |
| Liquid d1.3-ultra / decision models | P2 PRODUCT WATCH; P1 shared Arena evaluation | Только advisory классификация support/provider anomalies и неопасных synthetic inputs после privacy/access/license/cost gates. Сравнить rules/current model, abstention/calibration/p95/cost. Shared Growth Model Arena сохраняет LOCAL_PRIMARY + paid REVIEW-only; scoped budget не разрешает назначение платной модели executor/default или изменение routing policy. Никакого автоматического изменения Risk Engine, health advice, alerts или consent. |
| GigaAM Multilingual-v2 / shared RU–ES protocol → HIAIR-VOICE-004 | KEEP_FOR_LATER / WATCH | Core benchmark принадлежит AISTROYKA/Obra voice track с проектной изоляцией данных. HiAir может переиспользовать методику/разрешённые aggregate результаты, не construction audio или customer data. Новый voice UX не начинать до ACTION/release и принятого scope; license/runtime/permissions/manual fallback прежде install. |
| v2.video → существующая Growth Content Factory | P1 synthetic coordination, no publication | Один synthetic HiAir-проект в portfolio pilot из трёх: prompt/assets/render manifest/hash, visual/audio diff, restore/reproduce approved artifact, license provenance. Хранилище локально, publication/push OFF; без health claims, real location/health data или активации growth experiments. |
| AdvMMN image+weather → HIAIR-RESEARCH-BIAS-005 / HIAIR-RESEARCH-PROVIDERS-006 | P2 RESEARCH, full-method/data gate | Получить проверяемый полный метод, данные и license. Доступный accepted abstract и random cross-validation не доказательство качества на испанских станциях. Сравнить текущего provider и image+weather на independent chronological/location holdouts; PM2.5/PM10/NO2/O3 MAE/bias, fog/light/humidity confounds, missing images, uncertainty/privacy. До доступного полного текста/данных — BLOCKED_RESEARCH, не accuracy claim. Risk Engine и wellness wording неизменны. |
| Shared inference isolation / evidence memory → ASSURE-003 и existing records | P0 inventory, P1 audit evidence | Раздельные executor/reviewer context/permissions; проверить shared cache/runtime/credentials на реальной конфигурации, не покупать второй GPU по заголовку. Сохранять source/fixture/verifier hashes и discrepancy→fix→independent retest, не raw health/location/audio. Self-review не independent VERIFIED. |
| GigaChat 3.5 Omni / 4 / Compact; OpenClaw | P2 WATCH | Проверка upstream/license/hardware только перед подходящим пилотом. Без large downloads, noncommercial-to-commercial assumptions, замены текущего router/agent framework или secret provisioning. |
| Панели/видео об исполнении | REFERENCE_ONLY | Полезные идеи учтены в execution contract; отдельная обязательная product feature из ролика не возникает. |

**Сохраняемые границы:** approved Risk Engine/thresholds, honest null≠zero и source/observation/as-issued provenance, actual quality/freshness gate во всех LLM callers, account-scoped consent и поздние async results, wellness-only language, minimal aggregate health data, local-first revoke/delete и account-bound pending cleanup. Никакой diagnosis/emergency promise, production mock, silent store verification fallback, новой model authority или автоматической experiment activation. Release/device/restore evidence и production pager sink не закрываются unit tests.

### Контракт автономной разработки Cursor / Codex — применяется к очереди этого проекта

Это полный рабочий цикл из согласованного UNIVERSAL_CURSOR_AUTONOMOUS_PROMPT_RU.md, адаптированный к каноническим задачам проекта. Дополнение фиксирует план и критерии выполнения; само изменение документа не является реализацией или разрешением внешних операций.

1. **Установить факты и сохранить работу владельца.** Прочитать применимые AGENTS.md, .cursor/rules, канонические scope/acceptance/ADR, актуальный function registry и execution record. Проверить repository/remotes/default branch, текущие HEAD/ветку, git status, worktrees, runtime и lockfiles. Не выводить секреты, не применять reset --hard / clean -fd / force-push / автоматический stash чужого WIP, не коммитить чужие изменения. При конфликте использовать отдельный worktree от обоснованной базы.
2. **Согласовать base и планы.** Безопасно обновить refs; проверить релевантные открытые и недавно merged PR, base/head SHA, dependency chain, изменённые пути, review threads и настоящие checks/logs. Читать planning ref через git show без переключения пользовательского checkout. Не выбирать main или самый новый PR по одному названию/дате; сопоставить соседние ветки и local WIP. Сохранять новые sections main/implementation, переносить только недостающие требования; не сливать всю старую planning branch, не решать смысловые конфликты механическим ours/theirs. Если API недоступен, записать ограничение свежести и продолжить доступную локальную работу.
3. **Зафиксировать конечную очередь.** Для существующего task ID хранить source/ref, ожидаемое поведение, код/PR evidence, реальный gap, priority/dependencies, acceptance и следующую операцию. Отдельно учитывать отсутствует/частично/код есть/неизвестно; checkout/open PR/main; PASS/FAIL/NOT_RUN/SKIPPED/UNKNOWN; reviewer+SHA; MERGED/RELEASED. Порядок: реальные P0 → текущие функции и ближайший release → согласованные P1 → bounded research при выполненных условиях. Не превращать WATCH в install, не подменять обязательный corpus небольшим pilot и не раздувать очередь косметическими идеями.
4. **Делать завершённые вертикальные изменения.** Воспроизвести дефект или отсутствующий контракт, найти реальный caller, исправить минимально и полноценно, проверить, обновить task и перейти далее. Проследить UI/CLI/API → бизнес-правило → permissions → сохранение → fresh read-back → внешний эффект. Helper/adapter/policy не считается подключённым по наличию файла. Переиспользовать существующие router, calculator, schemas, ledger, UI и memory; без второго стека, production mocks, fake success или заглушек вместо законченной функции. Dependencies — по lockfile и проектной процедуре, без массового latest.
5. **Проверять нужное поведение.** Команды брать из реальных scripts/CI и действующих AGENTS. Отделять baseline failures от новых; для воспроизводимого бага по возможности fail-before/pass-after. Применять достаточные targeted, contract, DB/RLS, integration/E2E, native/UI, build и performance checks по риску. Проверять loading/empty/error/retry, права, keyboard/touch/размеры экрана и существующие утверждённые визуальные требования. Простая документационная правка не требует искусственных тестов. Local, CI, Simulator, physical device, Preview и production — отдельные доказательства.
6. **Закрепить независимую проверку и differential replay.** Baseline SHA и candidate SHA получают одинаковые synthetic inputs и reset state; стохастический model/tool response фиксируется и воспроизводится одинаково, а не генерируется дважды. Сравнивать ответы, persisted state, права и число effects; нормализовать только заранее обоснованные нестабильные поля. Версию verifier, gold/holdout, fixtures и thresholds фиксировать до правки; исполнитель не меняет oracle для собственного PASS. Известная внедрённая регрессия должна быть обнаружена. Для подтверждённого старого бага использовать принятый новый контракт, не сохранять ошибку ради parity. Проверять denial, revoked/wrong tenant, stale/missing data, timeout, partial failure, restart/retry/duplication и утечки через export/log/context; disposable DB и synthetic effects, с проверкой connection target.
7. **Не ослаблять приёмку.** Сохранять обязательные assertions, holdout, thresholds и сценарии. Не удалять тесты, не вводить необоснованные skips/timeouts, не глотать ошибки и не отключать ACL/security ради green. Изменение теста вслед за принятым контрактом обосновывать отдельно. FAIL/ERROR/TIMEOUT/NOT_RUN/SKIPPED/UNKNOWN не превращаются в PASS. Functional correctness, security и repeatability имеют отдельные verdict; повторения и corpus — по действующим project gates. Same-function replay доказывает детерминизм, но не заменяет сравнение разных revision и независимый oracle.
8. **Ревью и публикация результата.** Самопроверка diff плюс отдельный reviewer/subagent при доступности; передать ему требования, base/candidate, проверки и негативные сценарии. Разделять self-review, independent source review и formal GitHub APPROVED с точным commit_id. Исправлять подтверждённые findings и перепроверять затронутое. При недоступном reviewer записать IMPLEMENTED / REVIEW_PENDING, продолжая другие задачи. Перед commit/push проверить свой diff и весь отправляемый commit range существующим secret scanner, не печатая секреты. Проверить CI/deploy triggers. Разрешённая публикация — в проверенный remote и подходящий открытый Draft PR; закрытый/merged PR не контейнер новых изменений. При новом HEAD обновить применимые evidence; документировать точный docs-only delta, не переименовывать старый run в новый SHA.
9. **Автономия без обхода реальных границ.** В разрешённом implementation slice самостоятельно выполнять обратимые локальные работы, обычные решения и конфликты; не спрашивать «продолжать?» после каждой задачи. Общие записи последовательны; независимый research/review можно делегировать, начиная не более чем с двух тяжёлых workers и учитывая память. Executor/reviewer разделяют context/permissions, где возможно; shared model runtime/cache не считать независимым автоматически, но не требовать второй GPU без измеренной необходимости. Merge/production, remote migrations/customer data, paid API/heavy models, публикация/сообщения/торговые ордера требуют конкретного действующего scope. При внешнем gate сначала подготовить diff/SHA, target, последствия, проверки/rollback, заблокировать только зависимую операцию и продолжить остальное.
10. **Сохранить прогресс и закончить очередь.** Обновлять существующий docs/execution/AUTONOMOUS_PROGRESS.md или действующий эквивалент: base/HEAD/worktree, конечная очередь и зависимости, изменения, команды/среда/результаты, CI/review, blocker и следующая точная операция. Хранить discrepancy → проверенная причина → исправление → независимый retest/supersession без raw secrets/customer data; не создавать новый memory store и не превращать гипотезу в подтверждённую память. Перед потерей контекста сохранить checkpoint; после resume перечитать, проверить новый HEAD, identity/consent/approval/currentness и persisted outcome перед retry. Не повторять неудачную команду без новой гипотезы. Закончить, когда вся незаблокированная согласованная очередь выполнена и достаточно проверена, либо остаток зависит от конкретных внешних условий. Первый green CI, аудит, plan или scaffold не повод остановиться. Финальный русский отчёт: сценарии/переиспользованное, SHA/PR, фактические проверки, independent/formal review, merge/release отдельно, BLOCKED/NOT_RUN/REVIEW_PENDING, минимальное действие владельца и точка продолжения.

### Первоисточники новых кандидатов и граница уверенности

Первоисточники проверены основной исследовательской сверкой 2026-11-29; эта запись не устанавливает модели и не подтверждает их пригодность для продукта:

- Qwen Code v0.29.0: https://github.com/QwenLM/qwen-code/releases/tag/v0.29.0 .
- Qwen3.8-27B Super Adapter: https://huggingface.co/harness-hub/Qwen3.8-27B-super-adapter . Linked GGUF не был повторно оценён в card; Apple Silicon compatibility и benefit в наших задачах остаются измеряемыми gates.
- Psychoscript: https://github.com/anomalyco/psychoscript . Resume может повторно вызвать host-call; same call.key требует idempotency/transactional dedupe со стороны host. Из этого не следует доказанная изоляция ОС.
- GGUF supply-chain report: https://malspark.com/blog/malicious-gguf-models-hugging-face/ . Это исследовательский отчёт, не количество подтверждённых заражений; downloads не равны infections.
- OpenClaw: https://github.com/openclaw/openclaw — WATCH, без замены существующей orchestration.
- GigaAM: https://huggingface.co/ai-sage/GigaAM-Multilingual-v2 ; https://github.com/salute-developers/GigaAM .
- d1.3-ultra discovery: https://artificialanalysis.ai/decision-models/d1-3-ultra — до пилота дополнительно проверить официальный provider/API, доступ, license, privacy/retention и цены. Growth Model Arena сохраняет LOCAL_PRIMARY и paid REVIEW-only: отдельный бюджет не разрешает использовать платную модель как executor/default или молча менять routing policy.
- v2.video: https://github.com/agentnativeinc/v2 ; https://v2.video/ .
- AdvMMN: https://www.nature.com/articles/s41598-026-81611-w — публикация 2026-11-26; доступный accepted abstract не даёт воспроизводимой проверки полного метода, данных и локальной испанской применимости.
- GigaChat WATCH: https://huggingface.co/ai-sage/GigaChat3.5-Omni-432B-A28B ; https://github.com/salute-developers/gigachat4 .
- Differential verification background: https://www.anthropic.com/research/migrating-api-to-rust — опубликован 25 ноября 2026, вне 24-часового окна 28–29 ноября; это engineering reference, а не свежая новость и не основание переписывать продукт на Rust. Ссылки/ролики из дополнения 28 ноября сохраняются как контекст; ни один из них сам по себе не является acceptance evidence проекта.

## Сверка рекомендаций с кодом и конечная очередь — 2026-12-02

**PLANNING / GAP-ONLY.** CORE-1202-01 принадлежит существующим HIAIR-SEC-000 / release security gates; HIAIR-1202-01 — детализация HIAIR-RESEARCH-PROVIDERS-006 с HIAIR-PRED-002 / BIAS-005. Дублирующих forecast engines, очередей и новых product providers не создавать. Практические задания: [AI_RECONCILIATION_CURSOR_TASKS_2026-12-02.md](execution/AI_RECONCILIATION_CURSOR_TASKS_2026-12-02.md). Этот dated-раздел имеет приоритет для текущих статусов над историческими snapshots; сохранённые ниже/выше старые receipts не переименовывать.

### Что действительно изменилось в репозитории

Проверены GitHub refs/PR, исходники ограниченного task scope, CI metadata и логи 2 декабря 2026. Этот плановый проход не запускал приложение, тесты, устройства, production smoke или model benchmark.

| Поверхность | Свежо подтверждённый факт | Значение для очереди |
|---|---|---|
| main | `983229d1bdbedf9923e02207f1c6b5bd073144cd`; [#107](https://github.com/2qjckdknjf-ctrl/HiAir/pull/107), [#108](https://github.com/2qjckdknjf-ctrl/HiAir/pull/108), [#121](https://github.com/2qjckdknjf-ctrl/HiAir/pull/121), [#122](https://github.com/2qjckdknjf-ctrl/HiAir/pull/122), [#123](https://github.com/2qjckdknjf-ctrl/HiAir/pull/123) MERGED | Не открывать заново реализованные account/consent/freshness, website и StoreKit wiring задачи. New implementation — от актуального main после preflight. |
| Planning #104 | OPEN DRAFT, HEAD `2c537d69192a04fb9b5aafd9b336316edc91aa78`, mergeable=false | Согласовать current-main backlog и весь pending Nov29 history семантически; не переносить старую ветку поверх новых execution results через ours/theirs. |
| Build | #123 `5787ce9a264eb4bc41f79c911eb443bd3d018197` содержит 1.2/build347 и StoreKit scheme fix; main project.yml это подтверждает | PR сообщает simulator SubscriptionService PASS + archive/export, но upload/processing и App Store submit не отмечены выполненными. Это не device/store acceptance и не новая production API доставка. |
| Current iOS CI | [46423961191](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/46423961191) на main `983229d1` FAILURE: 298 tests, 1 failure; `testHungPostSyncReadIsUnavailableNotEmptyOrPremium`, reads=1 при expected=2 | Это существующий P0 release gate. Проверить scheduling/timeout contract и причину на воспроизводимом тесте; не называть установленной production поломкой и не ослаблять assertion/timeout ради PASS. |
| External gates | [External Blocker Ops 46806094838](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/46806094838), 02 Dec, exact main: FAILURE; EXT-003/004/005 INCOMPLETE, placeholders remain | Историческое MISSING=0 для credentials/legal URLs не равно complete owner/legal/store signoff. Утверждение старого CURRENT_DELIVERY_STATUS «sole remaining strict gate — device» больше не описывает все актуальные gates. Использовать существующие external IDs; не запрашивать уже имеющиеся credentials заново. |
| Physical / production | `REAL_DEVICE_QA_REPORT.md` всё ещё build346/`1d1ec8f2` BLOCKED; исторический API smoke `1d1ec8f2` с live AI | Current build347 физически не сертифицирован этим evidence. Новый live production fingerprint здесь NOT_RUN, прошлый receipt сохраняет дату/SHA. |
| AdvMMN | `ADVMMN_RESEARCH_GATE_2026-11-30.md`: RESEARCH_CLOSED_NO_ADOPTION; metadata/method/license reviewed, PDF endpoint shell; Spanish station holdout NOT_RUN | Не дублировать задачу «получить metadata/лицензию» и не считать полный воспроизводимый метод/локальный benchmark доказанными. Сохраняется no adoption и deterministic Risk Engine. |

### Матрица исключения дублей

| Входящий ID → канонический scope | Уже существует | Реальный gap / статус |
|---|---|---|
| CORE-1202-01 → HIAIR-SEC-000 / HIAIR-ASSURE-003; P0 | Dependency audit `pip-audit` в Backend CI, Dependabot для pip/actions/gradle, `secret_redaction.py` и negative tests, application Dockerfile + Cloudflare Containers. | **APPLICABILITY_UNKNOWN / LOCAL_INVENTORY_NOT_RUN.** Обычный Dockerfile/Colima не доказывает Docker Sandboxes. Нужны host/runner/tool/kit versions, binding/recipient audit и provenance; application dependencies не равны host toolchain. Manifest `infra/cloudflare/hiair-api/package-lock.json` содержит @cloudflare/containers 0.0.28, но этот npm directory отсутствует в прочитанном Dependabot config — конкретный coverage gap для проверки, не основание менять провайдера. |
| HIAIR-1202-01 → HIAIR-RESEARCH-PROVIDERS-006 / HIAIR-RESEARCH-BIAS-005 / HIAIR-PRED-002; P2 | `backend/app/services/forecast/validation.py`: immutable pairs, issued/target/availability timestamps, MAE/bias, temporal holdout, missing/stale/leakage accounting; tests существуют. `forecast/providers.py` и текущий Open-Meteo/CAMS path уже нормализуют forecast; Risk Engine отдельный deterministic consumer. | **RESEARCH_PROTOCOL_DELTA / AFTER_RELEASE_RUNTIME.** AIFS-COMPO/AirMPA — новые кандидаты в существующий benchmark, а не новая продуктовая архитектура. Нужны licensed retrievable as-issued data, station QA, geographic holdout, units/horizon/resolution alignment и честное сравнение с текущим forecast. Model run/Spanish holdout NOT_RUN. Обоснованный NO-GO или BLOCKED_DATA является допустимым завершением research assessment. |

### CORE-1202-01: целевой toolchain audit

[Docker security announcement](https://docs.docker.com/security/security-announcements/) описывает CVE-2026-136998 в Docker Sandboxes **>=0.43,<0.55**, fixed **0.55**: ранее approved secret binding и изменённый kit recipient требуют особого контроля. Это не blanket finding для Docker Engine/Desktop/Colima/Cloudflare Containers и не доказательство утечки HiAir.

- Read-only инвентаризация реально используемых host/runner tools, Sandboxes CLI отдельно, agent kit/MCP manifests, publisher/version/digest, dependency lock/installed-version receipts и secret binding recipient. Не печатать значения env/credentials, health records и точную location. Inventory фиксирует проверенные поверхности; отсутствующий доступ — UNKNOWN/NOT_RUN.
- Сохранить existing pip-audit, secret redaction, fail-closed store verification и account-scoped consent; не заменять audit framework. Для Python зависимостей, часть которых не pinned, записать реальные resolved versions и reproducibility gap; не делать массовый latest upgrade. Проверить точечное добавление dependency coverage для существующего Cloudflare npm path с текущим contract test.
- При confirmed affected Sandboxes не запускать новые secret-bearing kit jobs до remediation; подготовить конкретный version/change plan и проверить trust binding заново после смены recipient/digest. Если tool absent, не устанавливать его. Проверка/обновление глобального tooling, секретов, paid services и production остаётся в действующем authorization scope.
- Synthetic deny tests: changed recipient/digest при старом approval; revoked binding; unknown publisher/version; untrusted PR → production secret; canary in log/context/export. Никаких настоящих credentials/health data в payload. Наличие слова sandbox не доказывает OS/egress isolation.

AC: evidence-backed applicability verdict, inventory и coverage gap disposition; negative contracts применимого пути; exact SHA/tool version и sanitised receipt; отсутствие новых secret/consent полномочий. Не считать clean pip-audit подтверждением безопасности неизвестного host kit.

### HIAIR-1202-01: AIFS-COMPO / AirMPA в существующем Provider Benchmark

Источники проверены исследовательской сверкой 2 декабря; это **октябрьские материалы, не новости последних 24 часов**:

- [ECMWF AIFS-COMPO](https://www.ecmwf.int/en/about/media-centre/news/2026/aifs-compo-ai-atmospheric-composition-forecasting), 16 Oct 2026: experimental composition forecast, CAMS initial conditions; charts доступны, underlying data availability описана как будущая. Chart нельзя выдавать за доступный production API или скачанный dataset.
- [AirMPA arXiv:2610.25797](https://arxiv.org/abs/2610.25797), v1 19 Oct 2026: заявленный авторами шаг 0.4° / 12h, не street-level/hourly HiAir forecast. [Авторский repository](https://github.com/yhWang0712/AirMPA) подтверждён через GitHub на `47def8fc36f404a40468012228917d770819b8a3`, README blob `338c985afdbf6d01aacf1a624748b87bb63fb374`: reanalysis pretraining / CAMS-forecast posttraining, предыдущие два 12h поля, Python >=3.10, CPU onnxruntime по умолчанию. Five-day June 1–5, 2022 examples — layout/smoke, не полный validation corpus; weights/Zarr исключены из Git и требуют отдельных downloads. В просмотренном tree LICENSE path не найден: license gate UNVERIFIED, без юридического вывода. Доступность/лицензии/checkpoints проверить до execution. Результат статьи не равен измеренному выигрышу в Испании.

Сначала подготовить bounded research protocol, не меняющий runtime. До получения доступных и лицензированных данных законный итог — **BLOCKED_DATA / protocol ready**, без выдуманной MAE.

1. Составить доступность code/weights/data/API/retention/license/compute; фиксировать issuer/model version, source URL, timestamps, immutable checksums и права использования. Нет artifact/data — нет model run. Не скачивать большие модели или покупать доступ из-за записи в плане.
2. Переиспользовать validation harness. Добавить только недостающие поля/правила evaluation: pollutant + units/averaging period, station ID/type/QA, station coordinates versus grid/elevation, issued/available/valid time, lead time, interpolation/regridding policy, model/resolution/dataset version. Missing/null не заполняется нулём; 12h/grid output не превращается в real hourly observation.
3. Заранее заморозить chronological и geographic/station holdouts, sample minimum/coverage, leakage checks, существующие acceptance criteria и выбор baseline. Если согласованного численного порога улучшения нет, не изобретать его как обязательство внедрения; решение NO-GO/WATCH допустимо. Одинаковые station/time/pollutant/horizon pairs сравнивать с текущим Open-Meteo/CAMS forecast-as-issued и разрешёнными простыми baseline. Совпадение upstream CAMS учитывать как зависимость источников; observation/reanalysis, доступная после issuance, не выдаётся за прогноз.
4. После release/data/access gates выполнить offline benchmark: MAE/RMSE/bias, extreme-pollution slices, coverage/missingness, latency/cost и uncertainty отдельно. Не выбирать удачный город или часы post hoc. Протокол и baseline метрики фиксируются до сравнения, independent reviewer проверяет split/units/leakage.
5. Любой возможный shadow adapter — отдельно reviewed, OFF by default, без изменения production provider selection, risk/action thresholds, notification effects, user health/profile/precise-location sharing. Нет medical claims или обещания персональной защиты.

AC: воспроизводимый протокол + availability decision; при доступных данных — immutable manifests, same-pair comparative report и negative fixtures leakage/unit mismatch/unknown station/stale/missing/coverage holes. **Risk Engine, текущий forecast API, consent, freshness, auth/store verification и experiments OFF сохраняются.** P0 release/security closures идут раньше нового runtime; read-only research preparation может идти параллельно.

### Конечный порядок и безопасное продолжение

CORE inventory и существующие HIAIR-REL-001/EXT release blockers → закрытие доказанных текущих дефектов → P2 offline research при выполненных gates. Исходный task/preflight, base/main HEAD, caller→permissions→persistence→readback, same-task replay, independent review, no weakening, resume checkpoint и finite queue из Nov29 сохраняются. Первый green не завершает незакрытую очередь; внешняя зависимость блокирует только свой шаг.

Общие Growth/ROMA contracts — только готовый adapter и разрешённые обезличенные aggregate/provenance; отдельные project datasets/DB/storage/credentials сохраняются. LOCAL_PRIMARY + paid REVIEW-only общих Model Arena остаётся политикой, бюджет не разрешает paid executor/default. Не активировать #105 experiments, GigaAM/GigaChat/d1.3/v2.video/AdvMMN, Docker Sandboxes или AIFS/AirMPA по факту наличия в backlog. Merge/deploy/store submission/messages/real data operations требуют конкретного действующего scope.


## Сверка release evidence — 2026-12-04 Europe/Madrid

HIAIR-REL-001 / EXT003–005: main `18200fea1cbb3fc54d69b3e710fa8fccd7faa1c4` не изменился после03.12. [#124](https://github.com/2qjckdknjf-ctrl/HiAir/pull/124) MERGED — web Safari/tablet/contrast. Pages47051732771 SUCCESS; [iOS47051645376](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/47051645376) на `99d8b8b58b2609e24b0cd01e7d98014ceef11219` SUCCESS при SKIPPED build/unit steps. Он не закрывает прежний SubscriptionServiceTests.testHungPostSyncReadIsUnavailableNotEmptyOrPremium FAIL и не доказывает новый native build.

[External Blocker Ops47068414021](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/47068414021),03.12 09:39CET: EXT003/004/005 INCOMPLETE/placeholders. Исторический текст о закрытии external gates сохраняется с датой; текущий independent verdict BLOCKED. RELEASE_TRAIN.json blob `f8403592f386b08764e4e54fc9766030821cd055` всё ещё описывает346/source1d1ec8f2; REAL_DEVICE_QA_REPORT.md blob `27ecd6f63d5c46dd71cdecd3965f71648bdf7863` остаётся BLOCKED. Это требует reconciliation с build347, не нового implementation существующих Forecast/Action/Travel/Health.

P0: actual native test rerun и source→build→store→device provenance; P0: strict EXT003/004/005 evidence; P1: физическая347 QA, restore/account isolation/freshness и SC visual checks. EXT owner2qjckdknjf-ctrl; device verifier не назначен. AC: exact build/device/date/installer receipts, реальные restore и stale/missing-data negatives, полный независимый verdict; skipped/Library QA scenario не PASS. Не публиковать секреты или health data. Risk Engine и experiments OFF сохраняются.

PR104 metadata04.12: mergeable=true/behind, base.sha983229d1 отличается от отдельно разрешённого main18200fea; REF_METADATA_STALE. Вчерашнее mergeable=false не переносить как текущий подтверждённый CONFLICT. Main backlog blob неизменен; эта docs-only запись сохраняет прежний текст и не делает merge/deploy/store submission.

## Сверка 3–5 декабря 2026 — release, видео-приёмка и доверие к прогнозу

**Статус: плановая сверка, без новой реализации или релиза.** Это уточнение существующих HIAIR-REL-001 / HIAIR-RESTORE-308 / EXT-003–005, HIAIR-PRED-002 и HIAIR-RESEARCH-PROVIDERS-006 / BIAS-005. Оно не создаёт второй Forecast/Action engine и не возвращает уже закрытые исправления в очередь. Read-only snapshot 05.12: `main=18200fea1cbb3fc54d69b3e710fa8fccd7faa1c4`; planning #104 OPEN DRAFT `622408a392bf354f0152291e909bc1d8719ab36d`. Старое base.sha в PR metadata не заменяет прямое чтение main.

### Актуальное evidence и исправление устаревшей очереди

- #123 MERGED: 1.2/build347 и StoreKit scheme fix. #124 MERGED: web Safari/tablet/contrast. Повторно реализовывать эти изменения не нужно.
- Ручная запись общей Page от 04.12, 14:39 CET сообщает на exact source `18200fea`: старый Restore-тест прошёл 3/3 без изменения кода; полная native unit suite 298/298 PASS на отдельном iPhone 17 Pro simulator / iOS26.5 / Xcode27.2. Это **SOURCE_REPORTED_LOCAL_TESTED**, без нового независимого прогона в данной сверке. Прежний CI failure остаётся историческим наблюдением, текущая обязанность «исправить StoreKit» без воспроизведения отменена.
- Та же запись сообщает публичную App Store1.2 в ES/US; public marketing version не доказывает build/канал установки. Private ASC readback и физический iPhone17 Pro Max Restore/account isolation всё ещё NOT_RUN.
- `REAL_DEVICE_QA_REPORT.md` и delivery registry на main по-прежнему описывают build346. `APP_STORE_HANDOFF.md` отмечен в Page как старый build13. Их надо согласовать с фактически установленным/доступным кандидатом, сохранив исторические receipts.
- Последний прочитанный [External Blocker Ops от 04.12,15:38:46 UTC](https://github.com/2qjckdknjf-ctrl/HiAir/issues/7#issuecomment-7416180028): closure-readiness FAIL; evidence-completeness FAIL; EXT-003/004/005 INCOMPLETE (1/8,1/8,1/9). Наличие credentials или public listing не закрывает отсутствующие поля/подписи.
- #105 остаётся OPEN DRAFT `4eecba65b97f8efde7d7c11ba4d8b1b65c48f3eb`, experiments OFF. Уже проверенное измерение и код повторно не создавать; live совместную приёмку и release decision хранить отдельно.

### Конечная очередь без дублей

| Владелец существующей задачи / приоритет | Точное действие | Критерий приёмки |
|---|---|---|
| HIAIR-REL-001 / HIAIR-RESTORE-308 — P0 | Сверить exact source, private ASC app/version/build, канал установленного приложения и current API fingerprint; выполнить подготовленный сценарий на iPhone17 Pro Max. Сохранить отчёт build346 как историю. | Установленный version/build/канал прочитан с устройства; Restore завершает реальный путь с корректной server entitlement verification; account switch/revoke/expired/timeout не дают чужой Premium; evidence связывает source→artifact→store→device. Нет устройства = NOT_RUN/BLOCKED, unit/simulator PASS это не закрывает. |
| EXT-003/004/005 — P0 | Дополнить только фактически отсутствующие owner/legal/store fields. Для store handoff сначала прочитать уже загруженные en-US/ru кадры и метаданные; менять только несовпадающее с реальным кандидатом. | Свежие closure-readiness и evidence-completeness verdict с конкретными доказательствами. Не выдумывать подпись/approval; не загружать повторно актуальные кадры. |
| HI-1203-01 → HIAIR-REL-001 / PRED-002 — P1 acceptance | Добавить видеодоказательство к существующей матрице UX: Restore, account isolation, stale/missing forecast, offline/retry, ACTION и действующие locales/accessibility. | Sanitized видео привязано к build/source/device/test/времени; шаг, ожидаемый результат и серверный readback согласованы. Неполное/нечитаемое видео = INSUFFICIENT_EVIDENCE; AI-оценка указывает таймкоды и ограничения, итог подтверждается независимым reviewer. Видеоролик не заменяет event/database assertions и physical certification. |
| Forecast Confidence Engine → HIAIR-PRED-002 + RESEARCH-PROVIDERS-006/BIAS-005 — P1 protocol, P2 research runtime после release | Уточнить уже существующий план uncertainty от07.10: отдельно data completeness/freshness, stability of recommended window across as-issued forecast revisions, disagreement сопоставимых источников и calibrated forecast uncertainty. | Frozen baseline/candidate corpus, chronological+geographic holdouts, missing/stale/future/unit/time/source-dependency negatives. Нет ложного «процента точности» из completeness или provider spread. Stability/quality определены и версионированы; каждый результат содержит source/issued/valid time/horizon/method и понятное unavailable. Runtime adoption требует сравнительного отчёта, reviewer и отдельного release gate. |

### Что уже есть и переиспользуется

На main прочитаны:
- `backend/app/services/activity_plan_engine.py`: `_confidence` из missing fields, `_window_confidence` как минимум по всем точкам окна и deterministic ranking. Не строить заново агрегирование window confidence.
- `backend/app/services/forecast/quality.py`, `service.py` и `backend/app/models/forecast.py`: complete/partial/unavailable, live/cached/stale, missing metrics и provenance.
- `backend/app/services/forecast/validation.py`: as-issued pairs, availability/issued/target timestamps, temporal holdout, MAE/bias и missing/stale/leakage accounting.
- `docs/roadmap/HIAIR_PLAN_AMENDMENT_2026-09-23.md`, раздел Forecast uncertainty / scope clarification от07.10 уже требует source disagreement, calibrated intervals, extreme-event/out-of-domain tests и conservative deterministic handling.

Остаток — проверка того, какие предусмотренные uncertainty/stability acceptance условия реально не выполнены, и bounded delta в текущем evaluator. Сравнение погодного provider с AQI provider не является проверкой согласия по одному показателю. Общий upstream CAMS не считать двумя независимыми источниками. Не сглаживать реальные резкие ухудшения ради «стабильной» рекомендации; risk thresholds, ACTION, consent и privacy сохраняются.

Уточнения AI-разбора05.12 привязать к этой же задаче: **Recommendation Stability**, **Source Agreement**, **Data Freshness Gate**, **Constrained Explanation**, **Recommendation Evidence**. Freshness/quality gates уже существуют; остаток — полная трассировка конкретной рекомендации к разрешённым as-issued входам, версии deterministic правила, качеству/времени источника (включая CAMS только там, где он действительно использован) и основанию unavailable/низкого доверия. Объяснение получает только структурированные проверенные air/weather values и ограничения, сохраняет численные значения и не генерирует отсутствующий AQI, медицинскую гарантию или ложную независимость источников. Optional Qwen4 candidate проходит общий Growth availability/license/provenance/benchmark gate; упоминание модели в дайджесте не добавляет dependency и не разрешает доступ к health/precise-location data. Negative fixtures: invented AQI, altered units/time, stale source, unsupported citation, contradictory explanation and revoked data scope; итог reviewer подтверждает, а не самооценивает генератор. Сначала переиспользовать текущий explanation guardrail path.

### Исполнение и доказательства

Сначала AGENTS.md, CURRENT_DELIVERY_STATUS, DELIVERY_REGISTRY, master ACTION spec и текущие amendments; чистый checkout `/Users/alex/Projects/HIAir-main`, task_preflight и fresh refs. Owner/reviewer — роли release/mobile QA и data QA, персональное назначение пока TBD. P0→device closure; подготовка offline protocol/fixtures допустима параллельно внешнему gate. Старый iOS failure воспроизводить только при новой причине или обязательном gate, не исправлять код на основании одного прежнего счётчика. Не переносить manual/source-reported PASS в formal GitHub approval или device PASS.

Источники: [общая Page](https://chatgpt.com/space/page_4e502a751ae08191828dab993fd9631f), [main](https://github.com/2qjckdknjf-ctrl/HiAir/tree/18200fea1cbb3fc54d69b3e710fa8fccd7faa1c4), [#104](https://github.com/2qjckdknjf-ctrl/HiAir/pull/104), [#123](https://github.com/2qjckdknjf-ctrl/HiAir/pull/123), [#105](https://github.com/2qjckdknjf-ctrl/HiAir/pull/105), [device QA](https://github.com/2qjckdknjf-ctrl/HiAir/blob/18200fea1cbb3fc54d69b3e710fa8fccd7faa1c4/docs/release/qa/REAL_DEVICE_QA_REPORT.md).


## Сверка 6–9 декабря 2026 — release evidence и существующие AI-критерии

**PLANNING / GAP-ONLY.** Дельта к 05.12 и принятому портфельному scope от 08.12. Владельцы исполнения и независимого ревью остаются TBD. Исторические снимки выше сохраняются; реализация, merge, deployed API, artifact и physical acceptance — разные состояния.

### Проверенная дельта, без повторной реализации

- Main при чтении: `c9199fa3c927b947aee945ee23f322c65290e470`; #125/#129/#130/#131/#132 MERGED. Не повторять исправления локализованных risk labels и Insights gate, provenance build 347, Release UITest scheme `HiAirPhysicalInstalled`, инвентаризацию хоста, npm Dependabot coverage, исправления Python 3.9 и протокол AIFS/AirMPA. Последний уже PROTOCOL_READY / BLOCKED_DATA; эксперимент OFF.
- Planning head #104: `252b7387ea04a6611e3f194bad52b7829ddc6662`; сведения mergeability менялись между чтениями. Перед интеграцией заново сверить fresh main/head. Согласовать историю плана с main, сохранив execution results; не применять ours/theirs вслепую. Обновление документации не является разрешением на merge приложения.
- [RELEASE_TRAIN](https://github.com/2qjckdknjf-ctrl/HiAir/blob/c9199fa3c927b947aee945ee23f322c65290e470/docs/release/RELEASE_TRAIN.json) и HANDOFF от 07.12 сообщают API `30114ee5bc9bee23234c3a52434596b6998d91c3` и live-AI smoke PASS. Это source-reported receipt, не новый live probe от 09.12. Build 1.2/347; source SHA текущего API нельзя приписывать ранее установленному iOS бинарнику.
- [Физическая матрица 05.12](https://github.com/2qjckdknjf-ctrl/HiAir/blob/c9199fa3c927b947aee945ee23f322c65290e470/docs/execution/autonomous/PHYSICAL_QA_347_MATRIX_2026-12-05.md): iPhone 17 Pro, build 347 — dashboard/open и каталог monthly/yearly PASS, без покупки; Restore FAIL, Planner Action FAIL, paid Insights FAIL/PARTIAL. Во время прогона API был 1d1ec8f2; последующие source/API fixes не доказывают device PASS. На 07.12 устройство unavailable, Android не проверен, Play 404 по HANDOFF. Старый report для build 346 и simulator 298/298 не заменяют текущую физическую сертификацию.

### P0 — HIAIR-REL-001 / HIAIR-RESTORE-308 / EXT-003–005

**#136 — существующее исправление, не новая задача parser.** [PR #136](https://github.com/2qjckdknjf-ctrl/HiAir/pull/136), head `754a3a8f59d3318c64ba452c1c8624b3fb02c563`, OPEN: разбор реальной evidence form, валидные поля и UTC timestamp, scheduled BLOCKED без ложного incident, дедупликация комментариев issue #7 и strict manual/release mode. Исторические issue #7 COMPLETE от 05–08.12 при closure 4/8, 4/8, 7/9 нельзя считать валидированным signoff: parser мог принять progress prose за форму.

Текущий [Backend CI 48259996104](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/48259996104/job/148151162477) на 754a3a8 FAIL: `SimpleNamespace` без `report_dir` в `test_report_external_blocker_status.py`; dependency audit и DB smoke SKIPPED. iOS/Android CI на этом head SUCCESS; прежний all-green на 5b80d047 не переносится. Local 19 tests из PR body не подтверждают текущий полный CI. AC: устранить причину тестовой несовместимости, сохранить assertions и получить green exact-head CI. Неизменённый scheduled BLOCKED даёт 0 повторных комментариев; изменённый snapshot — 1. Malformed/missing report и collection failure остаются FAIL; strict mode при unready/incomplete также FAIL. Полнота формы не подтверждает содержание артефакта или полномочия подписанта. Hosted-поведение новой версии External Ops — NOT_RUN; отправку комментариев из планового прохода не запускать. Merge затрагивает backend/** и запускает production deploy workflow: требуется действующее разрешение на соответствующий release.

После свежего API readback и проверки installed build: settled Sandbox Restore → server entitlement → Planner Action → Insights; отдельно logout/account switch, stale entitlement/late callbacks и RU/EN risk label. Если iPhone 17 Pro Max из исходного сценария не проверен, не выдавать 17 Pro за эквивалентный receipt. Записать build/channel/API SHA/time/device/account role и независимый verdict. Устаревшие operator status/registry обновить по receipts. EXT forms, checkbox closure, store metadata/screenshots и physical matrix закрываются раздельно; существующие en-US/ru пакеты сначала прочитать.

### P1/P2 — уточнение существующих HIAIR-PRED-002 / HI-1203-01

Scope от 08.12 расширяет принятые confidence/provenance/explanation критерии, не создавая новый Forecast engine. Контент в поддерживаемых локалях связан с проверенными AQI/weather observations, source, timestamp, location granularity, units и freshness. Frozen corpus включает stale/missing/contradictory sources, неверную единицу, fabricated number и unsupported citation. AC: **0 выдуманных численных показателей** в обязательной выборке; неизвестное явно UNKNOWN/«недостаточно данных». Детерминированные Risk Engine и thresholds остаются вне LLM. Размер и состав корпуса фиксируются до запуска; completeness не выдаётся за прогнозную accuracy. UI-видео и таймкоды связываются с API readback; AI review может дать INSUFFICIENT_EVIDENCE, итог проверяет независимый reviewer.

Малые/local модели — только optional comparison качества, стоимости и latency после source/version/license/privacy gates. Название из дайджеста не добавляет dependency. P0 release первым; P2 provider/model runtime после gates. Dependabot #120 AGP/#117 Android, #127 containers и billing/health-connect majors сохраняют controlled HOLD; новые #133–135 требуют собственной проверки exact head. Не повторять уже слитые #110/#111/#114/#115/#126/#128. Итог исполнения: exact SHA, команды, результаты, независимое ревью и residual blockers. Это дополнение не является deploy/device сертификатом.


## Дельта 10 декабря 2026 — приёмка исправления #136

**PLANNING / GAP-ONLY.** Обновление существующих HIAIR-REL-001 / EXT-003–005; критерии от 09.12 сохраняются без повторной постановки. Main — `c9199fa3c927b947aee945ee23f322c65290e470`; planning #104 — `5aca605103d3661e97f1c80923134116c00913b3`. Root AGENTS и release/device evidence не изменились в текущем main.

В [#136](https://github.com/2qjckdknjf-ctrl/HiAir/pull/136) новый head `056d7356b6c7cdab00fb35fca90febb9bd7119c7`. [Diff от прежнего head](https://github.com/2qjckdknjf-ctrl/HiAir/compare/754a3a8f59d3318c64ba452c1c8624b3fb02c563...056d7356b6c7cdab00fb35fca90febb9bd7119c7) изолирует parser stub в `test_post_deploy_api_smoke.py`, чтобы он не заменял общий stdlib argparse, и добавляет regression assertion. **Задача исправить прежний `SimpleNamespace.report_dir` больше не является missing implementation.** Статус исправления — PR_OPEN / CI_BACKEND_PASS, без merge/deploy.

- [Backend CI 48261682453](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/48261682453/job/148156861645): backend gate, dependency audit и DB smoke реально SUCCESS; coverage 78.92% при gate 70%. Это CI-окружение, не production smoke.
- [iOS 48261682234](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/48261682234) и [Android 48261682196](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/48261682196) завершились SUCCESS, но native build/unit/lint steps были SKIPPED по changed-domain gate. Новой native или device сертификации нет.
- [External Ops 48415292035](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/48415292035) от 09.12, 22:59 CET выполнялся на старом main и завершился FAILURE в финальном strict step. [Issue #7](https://github.com/2qjckdknjf-ctrl/HiAir/issues/7#issuecomment-7567191490) повторил 4/8, 4/8, 7/9 и прежний COMPLETE. Этот прогон не проверяет новый reporter и не закрывает EXT.

Следующий остаток той же задачи: независимое ревью exact head и проверка нового scheduled/strict поведения в разрешённом execution scope после принятия изменения. Не повторять исправление parser и не переводить `OPEN` в `MERGED/DEPLOYED` по CI. Hosted External Ops новой версии, физический Restore/Action/Insights, store и owner/legal evidence остаются прежними gates. Source-reported API 30114ee5 от 07.12 и частичная physical QA 347 от 05.12 не являются свежими receipts 10.12. Обновление плана не запускает merge, production workflow или issue posting; перед записью и дальнейшей работой выполнить текущий task_preflight и сверить refs.

### HIAIR-1210-01 — consumer существующего Memory OS

**P1 / OPTIONAL_PROTOCOL_PILOT.** Alias существующих HIAIR-PRED-002 / HIAIR-ASSURE-003 и knowledge tasks: read/import adapter для проверенных lessons о качестве объяснений и evidence. Craft Sharing Protocol — ранний кандидат; до подключения сверить implementation spec, доступность и pinned version/commit. Источники: [ServiceNow, introducing CSP](https://www.servicenow.com/community/developer-blog/introducing-the-craft-sharing-protocol-an-open-protocol-for/ba-p/3628415) и [официальный repository](https://github.com/craftsharingprotocol/craftsharingprotocol). Это не новый Risk Engine, memory store или источник фактического AQI.

Первый срез — только synthetic или собственные очищенные lessons через существующий Memory OS, без DB/production изменений. Сохранять source commit/evidence, applicability/non-applicability, schema version, byte-exact digest, tenant/project ACL, immutable revision и expiry/revocation. Внешний craft считается недоверенными данными: он не становится системной инструкцией и не получает tool permissions. Import/promotion проверяет конкретную revision в рамках действующего разрешения; публичная публикация клиентских данных не входит в scope.

AC: roundtrip сохраняет точные bytes/digest и provenance; wrong-tenant, revoked, stale, malformed, tampered и unsupported-schema fixtures отклоняются либо попадают в quarantine. Проверить и разрешённый положительный сценарий. Изменённая revision не наследует старое approval, истёкший или отозванный lesson не используется в следующем объяснении. При неизвестной совместимости — BLOCKED_PROTOCOL, без нового runtime dependency. Read-only потребление не снимает HiAir live/device gates и не меняет deterministic AQI/Risk Engine, consent или пороги ACTION.
