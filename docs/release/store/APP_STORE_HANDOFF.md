# App Store Handoff

## App Metadata Draft
- App name: HiAir
- Subtitle: Daily air quality wellness companion
- Category: Health & Fitness
- Primary locale: en-US (RU localized in-app)
- Bundle ID: `com.hiair.app`
- Version: public App Store `1.2` build **347**; approved candidate `1.2.1` build **350** PENDING_DEVELOPER_RELEASE / MANUAL; physical iPhone app list on 2026-12-28 reads installed `1.2.1` (**350**)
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
- [x] ASC **1.2.1 (350)** VALID; App Store state **PENDING_DEVELOPER_RELEASE**; release type **MANUAL**.
- [x] Physical iPhone app list on 2026-12-28 reads installed **1.2.1 (350)**. This is not matrix PASS.
- [ ] Confirm login/signup/refresh/logout flow on 350.
- [ ] Confirm Dashboard/Planner/Insights/Symptoms/Settings on 350.
- [ ] Confirm privacy export/delete endpoints from the 350 app.
- [ ] HITL Sandbox restore/purchase outside XCTest.
- [ ] Owner manual release of 1.2.1; public listing remains 1.2 (347) until then.

## External Blockers
- Apple Developer account roles/permissions.
- App Store Connect metadata submission.
- Final legal wording sign-off.
