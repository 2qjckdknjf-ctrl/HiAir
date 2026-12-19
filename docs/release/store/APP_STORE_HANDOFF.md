# App Store Handoff

## App Metadata Draft
- App name: HiAir
- Subtitle: Daily air quality wellness companion
- Category: Health & Fitness
- Primary locale: en-US (RU localized in-app)
- Bundle ID: `com.hiair.app`
- Version: public App Store `1.2`; TestFlight candidate `1.2.1` (build **348**); paired iPhone still `1.2` (build **347**)
- Build introducing commit: `ac0d1b330c9352d0ebcea725e198f509cc51128a`
- Main tip at reconciliation: recorded in `docs/_operator/CURRENT_DELIVERY_STATUS.md`
- Privacy manifest: `mobile/ios/HiAir/PrivacyInfo.xcprivacy`
- Note: historical handoff once listed `0.1.0` / build 13; that row is obsolete for the current candidate. Public App Store marketing version and private ASC processing/channel remain separate owner-verified fields.

## Description Draft
HiAir helps users plan daily activity around heat and air quality trends, log symptoms, and receive personalized wellness-oriented suggestions. It is a wellness support app and not a medical device.

## Keywords Draft
- air quality
- heat safety
- wellness
- symptom log
- daily planner
- allergy support

## Age Rating Notes
- No explicit content, no gambling, no user-generated public sharing.
- Health/wellness information only; no diagnosis or treatment claims.

## Permissions and Reviewer Notes
- Internet: required for environmental data and account APIs.
- Notifications: used for optional risk alerts and briefing reminders.
- Location: user-provided coordinates flow currently used; if OS location permission is enabled later, update reviewer notes.

## Test Account Placeholder
- Email: `<APP_REVIEW_TEST_EMAIL>`
- Password: `<APP_REVIEW_TEST_PASSWORD>`
- Notes: account must include at least one profile and symptom log for Insights flows.

## TestFlight Checklist
- [x] TestFlight **1.2.1 (348)** uploaded via Xcode Cloud and ASC **VALID / READY_FOR_BETA_TESTING**.
- [ ] Owner install of 348 on the paired iPhone; device still **1.2 (347)**.
- [ ] Confirm login/signup/refresh/logout flow on 348.
- [ ] Confirm Dashboard/Planner/Insights/Symptoms/Settings on 348.
- [ ] Confirm privacy export/delete endpoints from the 348 app.
- [ ] HITL Sandbox restore/purchase outside XCTest.

## External Blockers
- Apple Developer account roles/permissions.
- App Store Connect metadata submission.
- Final legal wording sign-off.
