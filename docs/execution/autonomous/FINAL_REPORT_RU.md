# Итоговый отчёт — 2026-12-21

## Вердикт

**READY_FOR_OWNER_ACTION / PARTIAL_EXTERNAL_BLOCKERS**

Публичный релиз и physical certification **не** закрыты.

## Сделано

- TestFlight **1.2.1 (348)** VALID
- Production API **`b286ffa1`**: fingerprint `ff665c92`; legacy auth закрыт (410), invalid token отвечает ровно `Invalid Supabase token`
- Post-deploy + feature smokes PASS, live AI PASS (`llm_success_count=14`)
- Сайт hiair.io показывает Version 1.2, как живой App Store
- PR #147: локальный pytest и backend gate больше не ходят в production Supabase через `.env.local`
- iPhone сопряжён; на устройстве по наблюдению 2026-12-19 всё ещё **1.2 (347)**; 2026-12-21 телефон был заблокирован, повторное чтение версии ждало разблокировки
- Android emulator store-кадры 9/9 на телефоне и планшете, включая Auth и paywall Close
- На iPhone 347 без XCTest: живой RU dashboard, риск 20 / Низкий; это не полная матрица

## Owner next

1. Обновить TestFlight до **1.2.1 (348)**  
2. HITL Sandbox restore/purchase вне XCTest  
3. EXT подписи / screenshot packet  
4. Android + Play 200  
5. Явная команда на публичный App Review  
