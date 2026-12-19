# Screenshot Checklist

## App Store (iOS)
- [x] Auth screen (EN, Deep Glass 2026-08-19).
- [x] Onboarding/profile setup.
- [x] Dashboard with risk card and action list.
- [x] Planner with timeline strip.
- [x] Insights with pattern cards.
- [x] Symptoms / Health logging screen.
- [x] Settings with briefing + notification controls (no AI observability).
- [x] Settings subscription + paywall (title, length, $4.99/$39.99, Terms/Privacy, Restore).
- [x] iPhone 17 Pro + iPad Pro 13 + iPad Air 11 EN sets under `docs/brand/store-assets/asc-screenshots/`.
- [x] Promo MOV `docs/brand/store-assets/promo/hiair-promo-v4.mov` (rebuild for paywall 185).

## Google Play (Android)
- [ ] Recapture Deep Glass phone set (order: Dashboard → Planner → Insights → Symptoms → Paywall → Auth with Login primary). Previous Play upload (2026-08-11) predates v4.
- [ ] Auth/settings login block (Login above Register; Google OAuth; no Sign in with Apple).
- [ ] Dashboard.
- [ ] Planner.
- [ ] Insights.
- [ ] Symptoms.
- [ ] Settings (Restore, Manage subscription, hello@hiair.io).

Emulator recapture 2026-12-19: semantic 9/9 PASS on `hiair-qa-phone` and `hiair-qa-tablet`, including Auth with Log In primary, Sign Up secondary, Google OAuth, and no Sign in with Apple. Phone and tablet paywall store mode now show Restore, Terms, Privacy, Close, and the wellness disclaimer. Physical Android and Play upload remain owner gates. Evidence: `.evidence/android-screenshots/20261219-phone-en-dec19-paywall-close/` and `.evidence/android-screenshots/20261219-tablet-en-dec19-paywall-close/`.

## Quality Rules
- No debug text overlays.
- No placeholder developer credentials.
- No localhost URLs visible.
- Consistent wellness disclaimer wording.
- Dark/light readability validated where applicable.

## External Blockers
- Real device screenshot capture for final store uploads.

## ASC upload 2026-08-21
- [x] Uploaded Deep Glass to ASC 2026-08-21 (iPhone 6.7/6.5 + iPad 12.9, en-US+ru).
- [x] App Preview IPHONE_67/65 stereo MOV COMPLETE.
- Source pack: `docs/brand/store-assets/asc-screenshots/upload-deepglass-2026-08-21/` + `promo/hiair-promo-v4-iphone-asc.mov`.
