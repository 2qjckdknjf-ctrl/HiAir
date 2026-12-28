# Google Play Handoff

**Updated:** 2026-12-28  
**Identity target:** last GitHub Internal receipt **1.2.0 (305)**; owner report Alpha draft **307**; public Play storefront still HTTP 404  
**Application ID:** `com.hiair`  
**Do not publish production** until the owner verifies. Physical Android matrix remains blocked. Independent highest-used inventory is unavailable; do not hardcode next candidate 306.

## Listing Metadata (en-US)

- App name: HiAir
- Short description (≤80): `Air quality & heat day planner for safer outdoor time.`
- Full description:

```
HiAir helps you understand outdoor heat and air quality for your day. See personal risk guidance, safe windows to go outside, and simple next steps—wellness information, not medical advice.

• Live or cached air + heat risk for your area
• Daily planner with safer outdoor windows
• Private symptom journal (not social sharing)
• Optional Health Connect daily aggregates
• Premium insights, extra profiles, and alerts

HiAir Premium auto-renews until you cancel. Payment is charged to your Google Play account. Manage or cancel in Google Play → Subscriptions.

HiAir Premium Monthly — 1 month
HiAir Premium Yearly — 1 year

Terms of Use: https://hiair.io/terms/
Privacy Policy: https://hiair.io/privacy/
Support: hello@hiair.io

Accounts are for users 13+. HiAir is not a medical device and does not diagnose, treat, or provide emergency care.
```

- Category: Health & Fitness
- Contact: hello@hiair.io / https://hiair.io
- Privacy: https://hiair.io/privacy/

## Listing Metadata (ru-RU)

- Short description: `Планировщик воздуха и жары на день.`
- Full description:

```
HiAir помогает понять жару и качество воздуха на день. Персональный риск, безопасные окна для прогулки и понятные шаги — wellness-подсказки, не медицинский совет.

• Живые или кэшированные данные воздуха и жары
• План дня с более безопасными окнами на улице
• Личный дневник симптомов (без публичной ленты)
• Опциональные дневные агрегаты Health Connect
• Premium: инсайты, профили и оповещения

HiAir Premium продлевается автоматически, пока вы не отмените. Оплата списывается с аккаунта Google Play. Управление: Play → Подписки.

HiAir Premium Monthly — 1 месяц
HiAir Premium Yearly — 1 год

Условия: https://hiair.io/terms/
Конфиденциальность: https://hiair.io/privacy/
Поддержка: hello@hiair.io

Аккаунт только для 13+. HiAir не является медицинским изделием, не ставит диагнозы и не заменяет неотложную помощь.
```

## Binary

- versionName: `1.2.0` (override with `ANDROID_VERSION_NAME`)
- versionCode: last GitHub Internal receipt `305`. Owner report 2026-12-28: `307` accepted as Alpha draft, not public. Independent highest-used inventory was not obtained on 2026-12-28. Do not re-upload. Do not hardcode next candidate `306`. Name a new candidate only after a fresh Play inventory.
- compileSdk/targetSdk: `36`
- Signing: `mobile/android/keystore.properties` (gitignored)
- Release API: `https://api.hiair.io`
- Subscriptions: `hiair_premium_monthly` / `hiair_premium_yearly` (ACTIVE)

## Data Safety Draft

See `docs/release/store/DATA_SAFETY.md`.

## Content Rating Notes

- Non-violent, non-sexual, non-gambling.
- Health/wellness guidance only; not emergency/diagnostic software.
- Target age: 13+ (not designed for children).

## Testing Track Checklist

- [x] Internal testing track historically live (182).
- [x] Later Play Internal upload/edit commit SUCCESS recorded for Android 1.2.0 (302) in `docs/release/RELEASE_MANIFEST_302_2026-10-11.json`.
- [x] Last GitHub Internal upload Android 1.2.0 (305): signed Internal upload SUCCESS on 2026-12-26, run `51931495258`, edit `10351783112002448115`, AAB sha256 `dac345c693839a4fb52c1d788791f22effcc36488bbeefd5341133128544c169`. Public storefront remains 404. Production re-upload of 305 failed because the version code is already used.
- [ ] Owner report 2026-12-28: Android **307** accepted as Alpha draft, not public; **305** remains Internal. Independent Play highest-used inventory was not obtained. Do not re-upload. Do not hardcode next candidate 306.
- [ ] License testers can purchase Premium.
- [ ] Validate login/Google OAuth/session refresh/logout.
- [ ] Validate notification permission flow on Android 13+.
- [ ] Validate Health Connect Continue pre-prompt (no Skip).
- [ ] Validate release build with HTTPS API endpoint.

## App Access Notes

Provide review credentials in Play Console App access (do not commit the password):

- Email: value from `APP_REVIEW_TEST_EMAIL` in `backend/.env.local`
- Password: `APP_REVIEW_TEST_PASSWORD`

Reviewer path: Log in (primary) → Register secondary → Google via Custom Tabs (`hiair://auth/callback`). Dashboard, Planner, Insights, Symptoms, Settings Restore / Manage subscription / hello@hiair.io / Terms / Privacy. Paywall shows Monthly/Yearly title, length, Play price.

## Questionnaires still required in Console

See `docs/release/store/PLAY_CONSOLE_QUESTIONNAIRES.md`.

## External Blockers

- Owner verification before production track.
- Play Console questionnaires (content rating, target audience, data safety, advertising ID, health apps).
- Android Deep Glass screenshot recapture is emulator-complete 2026-12-19 (phone + tablet, 9/9 including Auth; phone paywall shows Restore, Terms, Privacy, Close). Play Console screenshot upload remains an owner gate. Existing public Play screenshots are from 2026-08-11, pre-v4.
- Source `targetSdk` is 36. Internal 305 is uploaded; public listing still needs Console promotion. This handoff does not certify physical Android or a public storefront.
