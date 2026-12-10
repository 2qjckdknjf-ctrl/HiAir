# Cursor — HiAir: CORE-1202-01 и HIAIR-1202-01
Дата постановки: 2026-12-02. Работа по текущему main и существующим каноническим ID.

## Цель и конечный результат

Выполни P0 проверку применимости Docker Sandboxes/сторонних agent kits, закрой только доказанные repository security coverage gaps и подготовь P2 протокол AIFS-COMPO/AirMPA в существующем Provider Benchmark. Существующие release blockers приоритетны; новые модели не требуются для выпуска HiAir. Read-only research подготовка может продолжаться параллельно внешнему device gate.

CORE-1202-01 → HIAIR-SEC-000 / HIAIR-ASSURE-003. HIAIR-1202-01 → HIAIR-RESEARCH-PROVIDERS-006 / HIAIR-RESEARCH-BIAS-005 / HIAIR-PRED-002. Это aliases рекомендаций, не новые автономные engine/roadmap.

## 0. Preflight и истинное состояние

1. Прочитай AGENTS.md, backend/AGENTS.md и mobile/AGENTS.md по затронутым путям, docs/_operator/CURRENT_DELIVERY_STATUS.md, DELIVERY_REGISTRY.json, docs/roadmap/HIAIR_MASTER_SPEC_2026_2027.md, HIAIR_PLAN_AMENDMENT_2026-09-23.md, docs/task-backlog.md и действующий AUTONOMOUS_PROGRESS.
2. Прочитай git status/worktrees/remotes/HEAD, сохрани user WIP. Canonical clean checkout — HIAir-main; legacy dirty HIAir не очищать и не использовать вслепую. Запусти действующий scripts/ops/task_preflight.py с --task и --resume, предварительно сверив help/schema.
3. Обнови refs и PR, затем конечную queue. Snapshot 02 Dec: main 983229d1bdbedf9923e02207f1c6b5bd073144cd; #107/#108/#121/#122/#123 MERGED. Не повторяй account/consent/freshness/StoreKit/website исправления. Planning #104 OPEN DRAFT 2c537d69192a04fb9b5aafd9b336316edc91aa78 CONFLICTING; docs reconciliation не означает merge приложения.
4. New code — от свежего main, отдельный bounded feature/fix branch после проверки текущего WIP/PR; не использовать closed PR как контейнер. Product sequence ACTION/release → later stages сохраняется.
5. Текущее evidence:
   - Build 347 / source 983229d1 merged. #123 описывает simulator/archive/export; upload, processing, public submission не доказаны этим PR.
   - iOS CI46423961191 на exact main FAILED: 298 tests, 1 failure testHungPostSyncReadIsUnavailableNotEmptyOrPremium, expected reads 2 / actual 1. Восстанови существующий release task, не объявляй неизвестную причину production инцидентом.
   - External Ops46806094838 на том же main FAILED 02 Dec: EXT-003/004/005 evidence placeholders incomplete. Credentials MISSING=0 из 30Nov не закрывает legal/ownership/store signoff.
   - Physical QA report всё ещё build 346 / source 1d1ec8f2 BLOCKED; fresh device proof 347 NOT_RUN. Historical API smoke 1d1ec8f2 не заменяет current live fingerprint.

## 1. CORE-1202-01 — P0 applied inventory

### Повторно использовать

Backend CI pip-audit, .github/dependabot.yml, backend/app/services/secret_redaction.py, backend/tests/test_secret_redaction_and_revocation.py, existing provider allowlist/revocation и release gates. Dockerfile/compose — текущая application infrastructure, не agent sandbox.

### Шаги

1. Read-only собери actual versions/provenance на доступных Mac/runner surfaces: Docker Engine/Desktop/Colima отдельно от Docker Sandboxes/sbx, kits/MCP/agent packages, publisher/digest/lock, execution/egress и secret-binding recipients. Никаких env values/private keys/health payload/точной location в выводе или model context. Нельзя устанавливать отсутствующий инструмент для аудита.
2. Сверь CVE-2026-136998 с official Docker announcement: affected Sandboxes >=0.43, <0.55; fixed 0.55. Изменённый kit recipient при старом approved secret binding — существенный negative case. Отсутствие Sandboxes dependency в product requirements не доказывает отсутствие tool на хосте.
3. Verdict каждой строки: confirmed affected / confirmed unaffected / not applicable on inspected surface / unknown-not-run. Для affected остановить новые secret-bearing kit jobs, подготовить targeted upgrade и повторную проверку binding; выполнять глобальное/credential изменение только в конкретно разрешённом scope. Не объявлять утечку и не ротировать все ключи по одному CVE.
4. Проверить coverage существующих manifests: backend/requirements.txt частично unpinned — зафиксировать actual resolved versions и reproducibility, без blanket latest. Cloudflare infra/cloudflare/hiair-api/package-lock.json фиксирует @cloudflare/containers 0.0.28; .github/dependabot.yml покрывает pip/actions/gradle, но не этот npm directory. Проверь backend/tests/test_dependabot_config.py, actual supported registry/manifest и добавь только обоснованный coverage gap с meaningful config check. Не менять Cloudflare/архитектуру.
5. В реально существующем agent binding path проверить synthetic negatives: changed recipient/digest, revoked approval, unknown publisher/version, untrusted PR → production credential, canary leakage. Если path отсутствует, записать N/A с evidence и не сооружать его ради теста.
6. Запустить применимые existing audit/redaction/config tests в локальной approved среде. Секрет-скан всей отправляемой history/diff выводит только paths/rule IDs; dependency audit результат привязать к environment/installed-version snapshot, а не к одному manifest.

### AC

- Проверенные host/runner/app surfaces и неизвестные явно разделены.
- Нельзя закрыть host Sandboxes risk результатом pip-audit/Docker Engine version.
- Existing store verifier, account/consent/freshness/secret redaction не ослаблены.
- Changed recipient/digest не наследует approval; no untrusted PR secret execution.
- Dependencies coverage receipt и exact versions, synthetic negatives без real secrets/health.
- Любой requiring external action residual — конкретный target/version/owner/next action, не общий «нужен доступ».

## 2. Существующие P0 release gates — не дублировать

Эти пункты принадлежат HIAIR-REL-001 и текущим EXT, не новым research ID.

- Для reads1≠2 сначала воспроизведи exact SubscriptionServiceTests failure. Сравни ImmediateNanosleeper race с accepted restore contract; возможную scheduling hypothesis подтвердить, затем минимальный deterministic fix. Не удаляй expected second read, не возвращай empty/premium при unavailable, не увеличивай timeouts без обоснования. Проверить late yielded entitlements, one sync only, account switch, timeout/cancel и old response ignored. Review и fresh exact-SHA CI/локальный iOS run отдельно.
- Для EXT-003/004/005 составь exact list отсутствующих evidence fields, сверь уже имеющийся owner/legal/store packet, приложи доступные подтверждения. Не заменяй placeholder выдуманной подписью/approval и не запрашивай существующие credentials повторно. Сохрани approved legal wording; owner signoff, если реально отсутствует, остаётся external gate.
- Device build 347: подготовь candidate/environment/commands/matrix, actual install/version check и store sandbox restore cases. Если нет physical hardware, NOT_RUN/BLOCKED; simulator или archive не закрывают device certification. Ни upload, ни purchase, ни public submission не следуют автоматически из слова «готово».
- Не разворачивай новый backend ради iOS/docs-only fix. Действующий production SHA проверяется отдельно при разрешённой release задаче; historical1d1ec8f2 receipt сохраняется.

## 3. HIAIR-1202-01 — P2 research delta

### Проверенные первоисточники и ограничения

- ECMWF AIFS-COMPO article 16 Oct 2026: experimental, CAMS initial conditions; charts available, underlying data availability future. Chart — не dataset/API. https://www.ecmwf.int/en/about/media-centre/news/2026/aifs-compo-ai-atmospheric-composition-forecasting
- AirMPA arXiv2610.25797 v1, 19 Oct 2026: 0.4°/12h авторская модель. Это не street/hourly production forecast. https://arxiv.org/abs/2610.25797
- Авторский repository https://github.com/yhWang0712/AirMPA подтверждён на main 47def8fc36f404a40468012228917d770819b8a3, README blob 338c985afdbf6d01aacf1a624748b87bb63fb374. README описывает reanalysis pretraining/CAMS-forecast posttraining и previous two 12h fields; five-day June 1–5, 2022 examples — layout/smoke, не validation corpus. Weights/Zarr исключены из Git; downloads отдельные. Python>=3.10, CPU onnxruntime default, CUDA отдельно. В просмотренном дереве LICENSE path не найден — license gate UNVERIFIED, без юридического вывода. Повторно проверить source/version/downloads перед исполнением.
- Это октябрьские материалы, не новости последних 24h. Метод/авторская метрика не доказывают пользу для HiAir.

### Уже существующее, не писать заново

backend/app/services/forecast/validation.py и backend/tests/test_forecast_validation.py: ForecastObservationPair, issued/target/availability, chronological cut, MAE/bias, missing/stale/future leakage. forecast/providers.py/service.py и действующие Open-Meteo/CAMS inputs. Deterministic air_risk_engine/air_score не менять.

AdvMMN metadata/license/method gate уже RESEARCH_CLOSED_NO_ADOPTION в docs/audit/ADVMMN_RESEARCH_GATE_2026-11-30.md. Полный воспроизводимый метод/Spanish holdout не доказаны; PDF shell и prior receipts не выдавать за локальный benchmark. Не открывать повторную generic metadata task.

### Исследовательская последовательность

1. Зафиксируй bounded protocol в существующем research/evaluation разделе: candidate/source/ref/license/access/checksums, supported pollutants/units/averaging periods, grid/time resolutions, issue/availability/valid times, compute estimate и разрешение downloads. Не скачивать weights/data, не устанавливать новой среды и не делать paid calls без соответствующего scope.
2. До benchmark доступны source/protocol/synthetic fixtures. Missing API/dataset/license → BLOCKED_DATA/ACCESS, а не fake baseline results. AIFS charts не scrape-ятся в псевдопрогноз; five-day AirMPA examples не закрывают chronological+geographic holdout.
3. Найди approved authoritative station data и сохранённые current forecasts-as-issued. Station ID/type/QA, coordinates/grid/elevation, sample period, timezone, pollutant definitions и units должны быть сопоставимы. PM mass concentration, AQI и gas mixing ratio не сравнивать как одинаковую величину; conversion требует явного valid rule/metadata. Local station data — не user health/precise-location corpus.
4. Заморозь chronological и geographic/station holdouts, sample-size/coverage requirements, extreme-event slices, interpolation/regridding и metrics/acceptance до запуска. No training/selection/tuning on holdout. Late observations/reanalysis не подменяют входной forecast. Candidate и current Open-Meteo/CAMS baseline получают одинаковые as-issued pairs/horizons; общую CAMS зависимость источников указать.
5. Переиспользуй evaluator; добавляй только недостающую data schema/validation/reporting для research path. Test unknown/mismatched station, timezone/valid time, issue after target, availability after target, duplicate station-time, wrong units, missing/stale source, grid/time coverage gaps. Не превращать 12h/grid output в real hourly readings.
6. После выполненных release/data/license/compute gates выполнить bounded offline benchmark с frozen manifests: MAE/RMSE/bias, coverage/missingness, extreme events и uncertainty, runtime/cost. Публиковать все preregistered slices, не только лучшие города. Independent reviewer проверяет splits/leakage/pair equivalence.
7. Обоснованные NO-GO/BLOCKED_DATA — допустимый окончательный результат assessment; не придумывай порог обязательного улучшения. Итог: NO_ADOPTION / WATCH / SHADOW_CANDIDATE с конкретным evidence и limitations. Даже SHADOW_CANDIDATE не включает runtime. Возможный adapter — отдельный OFF-by-default reviewed slice с no-effect replay; production provider selection, thresholds, notifications, health consent и experiments остаются прежними.

### AC

- Есть availability/license decision и reproducible protocol; UNKNOWN/NOT_RUN честно сохранены.
- Dataset/weights access, sample adequacy и lawful-use не выводятся из одного README/abstract.
- Same station/time/pollutant/horizon baseline comparison и chronological+geographic holdouts; fabricated/missing→0 forbidden.
- No Risk Engine/action threshold/medical-claim change, no user health or cross-project precise location transfer.
- Existing ACTION/forecast API работает прежним образом; new experiments/provider activation OFF.
- Если blocked до данных, закончить protocol/fixtures/review и конкретный acquisition gate; не заявлять MAE/production gain.

## 4. Проверки, конечность и отчет

Проверки выбирай по реальному diff: existing backend gate/forecast validation/integrity/redaction/Dependabot tests; SubscriptionService path — соответствующие Swift tests и current iOS gates. Docs-only protocol не требует искусственного runtime run. Baseline failure и regression своего change учитывать отдельно. No broad test retries без новой hypothesis; no skipped assertions/relaxed security for green.

Для code change сравни baseline/candidate на одинаковых fixtures/recorded inputs, frozen independent oracle и reset state; обязательный negative seeded regression должен обнаруживаться. Для stochastic model replay повторно не генерировать независимые outputs и не считать same-function double call cross-revision proof.

Independent reviewer проверяет diff/AC/negatives/environment. Formal GitHub approval с commit_id, local review, CI SHA, merged SHA, production fingerprint, signed artifact и physical installed build — отдельные поля. APPROVED прежнего SHA не переносится на новый код.

Обновляй существующий AUTONOMOUS_PROGRESS: конечная очередь по текущим ID, base/HEAD, facts/hypotheses, реальные commands/results, blockers, next operation и resume. Перед повтором effects сверяй identity/account generation/consent, forecast freshness и durable readback. Продолжай без вопроса «продолжать?» до закрытия всей доступной согласованной очереди; остановка только на конкретном residual external gate или done.

Не трогай чужой WIP, не force-push/auto-merge. Не выполнять production/store submission/messages/реальные purchases/data mutation из этого задания без конкретного разрешения. Shared Growth/ROMA — только ready adapter/approved aggregate provenance, отдельные project datasets/resources; LOCAL_PRIMARY + paid REVIEW-only не изменять. Финальный русский отчёт: что reused/fixed, что verified на каком SHA, test/review evidence, remaining BLOCKED/NOT_RUN, release отдельно и минимальный следующий шаг.

## GitHub evidence snapshot

- https://github.com/2qjckdknjf-ctrl/HiAir/pull/104
- https://github.com/2qjckdknjf-ctrl/HiAir/pull/123
- https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/46423961191
- https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/46806094838
- https://docs.docker.com/security/security-announcements/

## Актуализация исполнения — 5 декабря 2026

**Сначала прочитай раздел «Сверка 3–5 декабря 2026 — release, видео-приёмка и доверие к прогнозу» в [действующем backlog](../task-backlog.md).** Его свежие статусы и дедупликация имеют приоритет над snapshot02.12 выше. Это дополнение к тем же HIAIR-REL-001 / HIAIR-RESTORE-308 / EXT-003–005, HI-1203-01→REL/PRED и HIAIR-PRED-002 / RESEARCH-PROVIDERS-006 / BIAS-005, не новая очередь или Forecast engine.

1. **Preflight и сверка доказательств.** AGENTS, current registry, master ACTION spec, task_preflight и fresh main/PR. Snapshot05.12: main `18200fea1cbb3fc54d69b3e710fa8fccd7faa1c4`; #104 OPEN DRAFT. Зафиксируй актуальные source/artifact/store/device состояния раздельно, не полагайся на старое base.sha в PR metadata. Сохрани WIP и исторические receipts.
2. **P0 release.** Прежний Restore CI failure уже имеет source-reported повтор04.12:3/3 и вся native unit suite298/298 PASS на exact18200fea без изменения StoreKit. Это отменяет поручение «исправить reads1≠2» без нового воспроизведения. Следующий остаток — private ASC app/version/build, фактический установленный канал и физический iPhone17 Pro Max Restore/account isolation по подготовленной матрице. Устройство/ASC NOT_RUN не превращать в PASS на основании simulator или публичной версии1.2. Согласовать старые build346 QA/registry и build13 store handoff с фактическим кандидатом; сначала прочитать существующие en-US/ru кадры, менять только устаревшие. EXT-003/004/005 закрываются свежими полными evidence и strict verdict; credentials/public listing сами по себе их не закрывают.
3. **P1 видео-приёмка.** HI-1203-01 расширяет существующую QA-матрицу: exact build/source/device/test + очищенное видео/таймкоды + фактический server readback. AI review допускает INSUFFICIENT_EVIDENCE; итог — независимый reviewer. Не подменять physical/device/event assertions оценкой ролика.
4. **P1 protocol, P2 research runtime после release.** Пять пунктов05.12 — Recommendation Stability, Source Agreement, Data Freshness Gate, Constrained Explanation, Recommendation Evidence — дополняют уже существующие confidence/quality/provenance/evaluator. `_window_confidence` уже агрегирует минимум по всем точкам окна; план uncertainty от07.10 уже существует. Реализовывать только обнаруженный gap. Frozen as-issued baseline/holdouts, timestamps/units/source dependencies, stale/missing/false-AQI/unsupported-citation negatives; completeness не выдавать за calibrated accuracy. Optional Qwen4 проходит общий Growth availability/license/provenance/benchmark gate, без новой dependency по одному дайджесту. Объяснение сохраняет проверенные значения и неопределённость; Risk Engine и ACTION thresholds неизменны.
5. **Завершение.** CORE-1202-01 security и HIAIR-1202-01 provider research сохраняют свои gates. #105 experiments OFF; уже реализованные StoreKit/web/forecast/account/consent механизмы не создавать повторно. AUTONOMOUS_PROGRESS содержит конечную очередь, exact tested SHA, команды/результаты, local/source-reported/formal review отдельно и конкретные внешние блокировки. P0 device/release прежде нового runtime; protocol/fixtures могут готовиться параллельно. Полная приёмка требует условий из backlog; в данном плановом проходе новых runtime/device tests не было.


## Продолжение исполнения — 9 декабря 2026

**Сначала прочитай раздел «Сверка 6–9 декабря 2026 — release evidence и существующие AI-критерии» в [backlog](../task-backlog.md).** Это дополнение к HIAIR-REL-001 / RESTORE-308 / EXT-003–005 и PRED-002 / HI-1203-01, не новая очередь.

1. **Preflight.** Прочитай AGENTS, operator status/registry, master ACTION spec и актуальный plan amendment; выполни task_preflight в clean checkout. Сохрани WIP и получи fresh refs. Снимок main: `c9199fa3c927b947aee945ee23f322c65290e470`; #104 head: `252b7387ea04a6611e3f194bad52b7829ddc6662`. Старый PR base и меняющаяся mergeability не определяют текущий main. Согласуй planning history с execution results без слепого ours/theirs. Docs update, merge и deploy учитываются отдельно.
2. **Исключи дубли.** #125/#129/#130/#131/#132 merged. Уже есть локализованные risk labels, Insights gate, provenance build 347, HiAirPhysicalInstalled, host inventory/npm coverage/Python 3.9 fixes и AIFS/AirMPA protocol. Протокол BLOCKED_DATA, experiments OFF. Старый Restore CI reads 1≠2 имеет исторический повтор PASS; без нового воспроизведения StoreKit не переписывать. Физическая QA от 05.12 остаётся частичной.
3. **P0 — продолжи #136.** Head `754a3a8f59d3318c64ba452c1c8624b3fb02c563`: Backend CI 48259996104 FAIL на SimpleNamespace.report_dir; audit/DB smoke SKIPPED, iOS/Android SUCCESS. Установи причину несовместимости в полном suite, исправь минимально и повтори exact-head gate без ослабления assertions. Проверь scheduled BLOCKED/dedupe отдельно от strict FAIL. Missing/malformed report и collection failure остаются FAIL. Полнота формы не равна artifact/signature approval. Hosted External Ops новой версии NOT_RUN; local tests его не заменяют. Не отправляй комментарии issue #7 из планового прохода. Merge изменений backend/** запускает production deploy; выполнять только в разрешённом release scope.
4. **P0 — device/store.** Source-reported API 30114ee5 и smoke от 07.12 не являются live probe от 09.12. Сначала actual API fingerprint, затем installed 1.2/347/channel/device и settled Sandbox Restore → entitlement → Action/Insights. Проверить account isolation, late callbacks и localized labels. 05.12 на 17 Pro dashboard/catalog PASS без покупки, Restore/Action/Insights FAIL/PARTIAL; тогда API был 1d1ec8f2. Это основание ретестировать последующие fixes, не доказанная новая production регрессия. 17 Pro Max, Android и ASC/screenshots проверяются отдельно. EXT 4/8, 4/8, 7/9 и ошибочные COMPLETE в issue #7 не равны signoff. Старые operator/QA записи обновить с датой/версией, сохранив историю.
5. **P1 — проверяемый локализованный контент.** Продолжить существующие PRED-002 Recommendation Stability / Source Agreement / Freshness Gate / Constrained Explanation / Evidence и HI-1203-01 video QA. Frozen inputs сохраняют source/time/location granularity/units; обязательны stale/missing/contradictory data, false AQI и unsupported citation negatives. Критерий: 0 fabricated numeric metrics в обязательном корпусе; UNKNOWN не становится 0. Детерминированные AQI/Risk Engine/thresholds не передаются LLM. Видео, таймкод и API readback проверяет независимый reviewer; AI verdict INSUFFICIENT_EVIDENCE допустим. Малые/local модели optional после официального source/license/version и одинакового quality/cost benchmark.
6. **Завершение.** В AUTONOMOUS_PROGRESS — конечная очередь по existing IDs, exact tested SHA/env/build, команды и результаты. Source-reported/local/hosted/device/formal review разделить. Dependency HOLD сохранять с доказательствами, без blanket latest. Зафиксировать независимый verdict, rollback и конкретный residual gate; недоступное оборудование NOT_RUN. Docs/protocol не требуют искусственных runtime-прогонов. Store purchase/upload/public submission/deploy не разрешены этим plan update.


## Уточнение исполнения — 10 декабря 2026

Прочитай «Дельта 10 декабря 2026 — приёмка исправления #136» в [backlog](../task-backlog.md). Для HIAIR-REL-001 / EXT-003–005 прежний `report_dir` failure исторический: #136 head `056d7356b6c7cdab00fb35fca90febb9bd7119c7` уже изолирует общий argparse stub, имеет regression assertion и [Backend CI PASS](https://github.com/2qjckdknjf-ctrl/HiAir/actions/runs/48261682453) с выполненными audit/DB smoke. Повторное исправление не создавать.

После AGENTS/task_preflight и свежих refs продолжить с независимого exact-head review и оставшихся acceptance gates. iOS/Android workflow SUCCESS здесь содержит native steps SKIPPED, не новый unit/device PASS. #136 остаётся OPEN/unmerged; scheduled External Ops 48415292035 на main c9199fa3 использовал прежний код и упал на strict step. Новое hosted поведение scheduled/strict/dedupe ещё NOT_RUN. При последующей разрешённой проверке сохранять критерии 09.12: BLOCKED не скрывает реальную ошибку сбора; strict fail и доказательность EXT не ослабляются. Отправка комментариев и production deploy не следуют из планового обновления.

Новых physical/store/API receipts в текущем main не обнаружено; продолжать существующие Restore/Action/Insights и EXT задачи без повторения уже merged fixes. В отчёте раздельно указать current source, проверенный CI job, native SKIP, OPEN PR, API receipt date и physical build/date.

**HIAIR-1210-01 → PRED-002 / ASSURE-003 / existing knowledge tasks.** Optional CSP read/import consumer через существующий Memory OS; перед подключением проверить официальный spec, доступность и pinned implementation commit. Первый срез — synthetic/свои sanitized lessons, roundtrip и негативные tests, без DB/production изменений. Contract: source commit/evidence, applicability/non-applicability, schema version, byte-exact digest, tenant/project ACL, immutable revision, expiry/revocation. Wrong-tenant/revoked/stale/malformed/tampered/unsupported schema → reject или quarantine; разрешённый положительный сценарий также проходит проверку. Approval относится к конкретной revision и действующему scope. Craft остаётся недоверенными данными, не системной инструкцией и не разрешением на tools. Не создавать второй memory store или Risk Engine; read-only lessons не заменяют current AQI inputs и live/device acceptance. Полный scope и источники — в сегодняшнем backlog.
