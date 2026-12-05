# HANDOFF — continue autonomous HiAir development

## Current goal

Close Dec 5 P0 release-evidence queue; keep physical/store honesty.

## Active task

Physical device is intermittently **Locked** for XCTest (devicectl launch can succeed while xcodebuild waits on unlock). Owner unlock for Restore/Action/Insights re-run. Remaining EXT signatures still owner-only.

## Last confirmed results

- **PR #125 MERGED** → `282744e3174ce9aac48c5042c2e90583acaef38e` on `hiair/main`
- **Production API deploy PASS** (Actions run `47533377874`): live `deploy_git_sha=282744e3` (locale risk labels now live)
- **post_deploy_api_smoke --require-live-ai PASS** (`llm_success_count=7`)
- EXT closure after factual checkbox updates: #4 **4/8**, #5 **4/8**, #6 **7/9** (still NOT_READY; no forged signatures)
- Physical: dashboard+catalog PASS earlier; Restore/Action/Insights still FAIL/blocked; latest restore retry blocked by device lock
- Android: still no adb device; Play public `com.hiair` **404**

## Working branch

`cursor/dec5-release-evidence-closure-2026-12-05` @ `1a4de3f5` (merged via #125). Follow-up docs may be ahead of that tip.

## Next concrete actions

1. Unlock iPhone → re-run Restore + Action + Insights UITests against installed 347 + live API `282744e3`.
2. Owner: signed legal (#4), rotation/access approvals (#5), final screenshot packet attach (#6).
3. Connect physical Android when available.
4. Play public storefront remains 404 (#80).

## Do not

- Touch legacy dirty `/Users/alex/Projects/HIAir`
- Invent device/store PASS or forge EXT signatures
- Force-push protected main
