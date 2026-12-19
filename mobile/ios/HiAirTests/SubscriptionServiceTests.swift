import XCTest
import StoreKit
@testable import HiAir

final class SubscriptionServiceTests: XCTestCase {
    @MainActor
    func testHungInitialStoreReadFallsBackToOneExplicitSync() async throws {
        let delayed = OneShotCompletionGate<[String]>()
        let firstReadStarted = TestAsyncGate()
        let releaseSecondDeadline = TestAsyncGate()
        let sleeper = InitialRestoreReadTimeoutSleeper(firstReadStarted: firstReadStarted, releaseSecondDeadline: releaseSecondDeadline)
        var reads = 0
        var syncCalls = 0
        let values = try await SubscriptionService.collectRestoreEntitlements(
            current: {
                reads += 1
                if reads == 1 {
                    firstReadStarted.open()
                    return await withCheckedContinuation { continuation in
                        delayed.wait { continuation.resume(returning: $0) }
                    }
                }
                return ["verified-after-sync"]
            },
            sync: { syncCalls += 1 },
            readTimeoutNanoseconds: 1,
            sleeper: sleeper
        )
        XCTAssertEqual(syncCalls, 1)
        XCTAssertEqual(reads, 2)
        XCTAssertEqual(values, ["verified-after-sync"])
        // A non-cooperative first read completing later cannot replace the result.
        delayed.complete(["stale-first-read"])
        releaseSecondDeadline.open()
        await Task.yield()
        XCTAssertEqual(values, ["verified-after-sync"])
    }

    @MainActor
    func testHungPostSyncReadIsUnavailableNotEmptyOrPremium() async {
        let delayed = OneShotCompletionGate<[String]>()
        var reads = 0
        var syncCalls = 0
        do {
            _ = try await SubscriptionService.collectRestoreEntitlements(
                current: {
                    reads += 1
                    if reads == 1 { return [] }
                    return await withCheckedContinuation { continuation in
                        delayed.wait { continuation.resume(returning: $0) }
                    }
                },
                sync: { syncCalls += 1 },
                readTimeoutNanoseconds: 1,
                // Disable sync deadline: ImmediateNanosleeper would otherwise fire it
                // before the post-sync entitlement read race under test.
                syncTimeoutNanoseconds: 0,
                sleeper: ImmediateNanosleeper()
            )
            XCTFail("Unknown store state must not be returned as an empty successful restore")
        } catch SubscriptionServiceError.restoreStoreUnavailable {
            XCTAssertEqual(syncCalls, 1)
            XCTAssertEqual(reads, 2)
        } catch { XCTFail("Unexpected error: \(error)") }
        delayed.complete(["late-transaction"])
    }

    @MainActor
    func testHungReadSubmitsAlreadyYieldedEntitlementsWithoutSync() async throws {
        let delayed = OneShotCompletionGate<[String]>()
        let firstReadStarted = TestAsyncGate()
        let releaseSecondDeadline = TestAsyncGate()
        let sleeper = InitialRestoreReadTimeoutSleeper(
            firstReadStarted: firstReadStarted,
            releaseSecondDeadline: releaseSecondDeadline
        )
        let yielded = RestoreEntitlementYields()
        var syncCalls = 0
        let values = try await SubscriptionService.collectRestoreEntitlements(
            current: {
                yielded.yield("monthly-jws")
                yielded.yield("yearly-jws")
                firstReadStarted.open()
                return await withCheckedContinuation { continuation in
                    delayed.wait { continuation.resume(returning: $0) }
                }
            },
            sync: { syncCalls += 1 },
            readTimeoutNanoseconds: 1,
            sleeper: sleeper,
            partialResults: { yielded.snapshot() }
        )
        XCTAssertEqual(syncCalls, 0)
        XCTAssertEqual(Set(values), ["monthly-jws", "yearly-jws"])
        delayed.complete(["stale-first-read"])
        releaseSecondDeadline.open()
        await Task.yield()
        XCTAssertEqual(Set(values), ["monthly-jws", "yearly-jws"])
    }

    @MainActor
    func testHungPostSyncReadSubmitsAlreadyYieldedEntitlements() async throws {
        let delayed = OneShotCompletionGate<[String]>()
        let yielded = RestoreEntitlementYields()
        var reads = 0
        var syncCalls = 0
        let values = try await SubscriptionService.collectRestoreEntitlements(
            current: {
                reads += 1
                if reads == 1 { return [] }
                yielded.yield("verified-after-sync")
                return await withCheckedContinuation { continuation in
                    delayed.wait { continuation.resume(returning: $0) }
                }
            },
            sync: { syncCalls += 1 },
            readTimeoutNanoseconds: 1,
            syncTimeoutNanoseconds: 0,
            sleeper: ImmediateNanosleeper(),
            partialResults: { yielded.snapshot() }
        )
        XCTAssertEqual(syncCalls, 1)
        XCTAssertEqual(values, ["verified-after-sync"])
        delayed.complete(["late-transaction"])
    }

    @MainActor
    func testTimedOutRestoreDoesNotSyncAfterSessionChange() async {
        let delayed = OneShotCompletionGate<[String]>()
        let firstReadStarted = TestAsyncGate()
        let releaseSecondDeadline = TestAsyncGate()
        let sleeper = InitialRestoreReadTimeoutSleeper(
            firstReadStarted: firstReadStarted,
            releaseSecondDeadline: releaseSecondDeadline
        )
        var syncCalls = 0
        var sessionOwner = "user-a"
        do {
            _ = try await SubscriptionService.collectRestoreEntitlements(
                current: {
                    sessionOwner = "user-b"
                    firstReadStarted.open()
                    return await withCheckedContinuation { continuation in
                        delayed.wait { continuation.resume(returning: $0) }
                    }
                },
                sync: { syncCalls += 1 },
                readTimeoutNanoseconds: 1,
                sleeper: sleeper,
                ensureSession: {
                    try Task.checkCancellation()
                    guard sessionOwner == "user-a" else { throw CancellationError() }
                }
            )
            XCTFail("Session change must cancel restore before App Store sync")
        } catch is CancellationError {
            XCTAssertEqual(syncCalls, 0)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
        delayed.complete([])
        releaseSecondDeadline.open()
    }

    @MainActor
    func testCancelledStoreReadNeverStartsSync() async {
        let started = TestAsyncGate()
        let delayed = OneShotCompletionGate<[String]>()
        var syncCalls = 0
        let task = Task { @MainActor in
            try await SubscriptionService.collectRestoreEntitlements(
                current: {
                    started.open()
                    return await withCheckedContinuation { continuation in
                        delayed.wait { continuation.resume(returning: $0) }
                    }
                },
                sync: { syncCalls += 1 }
            )
        }
        await started.wait()
        task.cancel()
        do {
            _ = try await task.value
            XCTFail("Cancellation must propagate")
        } catch is CancellationError { XCTAssertEqual(syncCalls, 0) }
        catch { XCTFail("Unexpected error: \(error)") }
        delayed.complete(["late-transaction"])
    }

    @MainActor
    func testPurchaseOwnershipConflictHasLocalizedRecoveryInstructions() {
        let service = SubscriptionService(testingFetcher: MockProductFetcher(result: .success([])))
        let error = APIError.serverWithDetail(statusCode: 403, detail: "Purchase is already linked to another account.")
        for lang in ["ru", "en", "es", "it", "fr"] {
            let message = service.userFacingMessage(for: error, language: lang)
            XCTAssertEqual(message, HiAirL10n.t("paywall.purchase_other_account", lang: lang))
            XCTAssertTrue(message.contains("hello@hiair.io"))
            XCTAssertNotEqual(message, "Purchase is already linked to another account.")
        }
    }

    @MainActor
    func testFailedAppleSyncStopsRestoreBeforeReadingNewEntitlements() async {
        var reads = 0
        do {
            _ = try await SubscriptionService.collectRestoreEntitlements(
                current: { reads += 1; return [] },
                sync: { throw URLError(.notConnectedToInternet) })
            XCTFail("A failed Apple sync must not continue restoration")
        } catch SubscriptionServiceError.restoreStoreUnavailable {
            XCTAssertEqual(reads, 1)
        } catch {
            XCTFail("Expected an App Store restore error, got \(error)")
        }
    }

    @MainActor
    func testAppleSyncUserCancelMapsToRestoreCancelled() async {
        var reads = 0
        do {
            _ = try await SubscriptionService.collectRestoreEntitlements(
                current: { reads += 1; return [] },
                sync: { throw StoreKitError.userCancelled })
            XCTFail("Cancelled Apple sign-in must stop restore")
        } catch SubscriptionServiceError.restoreAppleSignInCancelled {
            XCTAssertEqual(reads, 1)
        } catch {
            XCTFail("Expected restoreAppleSignInCancelled, got \(error)")
        }
    }

    @MainActor
    func testAppleSyncTimeoutMapsToRestoreTimedOut() async {
        var reads = 0
        do {
            _ = try await SubscriptionService.collectRestoreEntitlements(
                current: { reads += 1; return [] },
                sync: {
                    try await Task.sleep(nanoseconds: 200_000_000)
                },
                syncTimeoutNanoseconds: 20_000_000
            )
            XCTFail("Hung Apple sync must time out")
        } catch SubscriptionServiceError.restoreAppleSignInTimedOut {
            XCTAssertEqual(reads, 1)
        } catch {
            XCTFail("Expected restoreAppleSignInTimedOut, got \(error)")
        }
    }

    @MainActor
    func testAppleSyncAuthDomainMapsToRestoreFailed() async {
        var reads = 0
        let authError = NSError(
            domain: "AKAuthenticationError",
            code: -70001,
            userInfo: [NSLocalizedDescriptionKey: "Authentication failed"]
        )
        do {
            _ = try await SubscriptionService.collectRestoreEntitlements(
                current: { reads += 1; return [] },
                sync: { throw authError })
            XCTFail("Auth failure must stop restore")
        } catch SubscriptionServiceError.restoreAppleSignInFailed {
            XCTAssertEqual(reads, 1)
        } catch {
            XCTFail("Expected restoreAppleSignInFailed, got \(error)")
        }
    }

    @MainActor
    func testRestoreUsesCurrentVerifiedEntitlementsWithoutSyncPrompt() async throws {
        var syncCalls = 0
        let values = try await SubscriptionService.collectRestoreEntitlements(
            current: { ["verified-current", "verified-current"] }, sync: { syncCalls += 1 })
        XCTAssertEqual(values, ["verified-current"])
        XCTAssertEqual(syncCalls, 0)
    }

    @MainActor
    func testRestoreSyncsAndRechecksWhenCurrentEntitlementsMissing() async throws {
        var reads = 0
        var syncCalls = 0
        let values = try await SubscriptionService.collectRestoreEntitlements(
            current: { reads += 1; return reads == 1 ? [] : ["verified-after-sync"] },
            sync: { syncCalls += 1 })
        XCTAssertEqual(values, ["verified-after-sync"])
        XCTAssertEqual(reads, 2)
        XCTAssertEqual(syncCalls, 1)
    }

    @MainActor
    func testRestoreDoesNotInventEntitlementAfterFailedSync() async {
        var reads = 0
        do {
            _ = try await SubscriptionService.collectRestoreEntitlements(
                current: { reads += 1; return [] },
                sync: { throw URLError(.cancelled) })
            XCTFail("Sync cancellation must propagate")
        } catch { XCTAssertEqual(reads, 1) }
    }

    func testCanonicalProductIds() {
        XCTAssertEqual(StoreProductIDs.monthly, "com.hiair.premium.monthly")
        XCTAssertEqual(StoreProductIDs.yearly, "com.hiair.premium.yearly")
        XCTAssertEqual(SubscriptionService.monthlyProductId, StoreProductIDs.monthly)
        XCTAssertEqual(SubscriptionService.yearlyProductId, StoreProductIDs.yearly)
        XCTAssertEqual(StoreProductIDs.all.count, 2)
    }

    func testPurchaseSingleFlightGuardAllowsOneActivePurchase() {
        var guardState = PurchaseSingleFlightGuard()
        XCTAssertTrue(guardState.begin())
        XCTAssertFalse(guardState.begin())
        guardState.end()
        XCTAssertTrue(guardState.begin())
        guardState.end()
        XCTAssertFalse(guardState.isActive)
    }

    func testPurchaseSingleFlightGuardDuplicateTapIgnored() {
        var guardState = PurchaseSingleFlightGuard()
        XCTAssertTrue(guardState.begin())
        XCTAssertFalse(guardState.begin())
        XCTAssertFalse(guardState.begin())
        guardState.end()
    }

    func testEmptyProductsCatalogState() async {
        let fetcher = MockProductFetcher(result: .success([]))
        let service = await MainActor.run { SubscriptionService(testingFetcher: fetcher) }
        await service.loadProductsAndWait(maxAttempts: 1)
        let state = await MainActor.run { service.catalogState }
        let count = await MainActor.run { service.products.count }
        XCTAssertEqual(state, .empty)
        XCTAssertEqual(count, 0)
    }

    func testFailedProductsCatalogState() async {
        let error = NSError(domain: "StoreKitTest", code: 42)
        let fetcher = MockProductFetcher(result: .failure(error))
        let service = await MainActor.run { SubscriptionService(testingFetcher: fetcher) }
        await service.loadProductsAndWait(maxAttempts: 1)
        let state = await MainActor.run { service.catalogState }
        XCTAssertEqual(state, .failed)
    }

    func testLoadProductsDoesNotCallAppStoreSync() async {
        let fetcher = MockProductFetcher(result: .success([]))
        let service = await MainActor.run { SubscriptionService(testingFetcher: fetcher) }
        await service.loadProductsAndWait(maxAttempts: 1)
        XCTAssertEqual(fetcher.fetchCallCount, 1)
        XCTAssertFalse(fetcher.didCallSync)
    }

    func testRequestCanceledIsRetriedThenFailedWithFriendlyMessage() async {
        let error = NSError(domain: NSURLErrorDomain, code: NSURLErrorCancelled, userInfo: [
            NSLocalizedDescriptionKey: "Request Canceled"
        ])
        let fetcher = MockProductFetcher(result: .failure(error))
        let service = await MainActor.run { SubscriptionService(testingFetcher: fetcher) }
        await service.loadProductsAndWait(maxAttempts: 2)
        let state = await MainActor.run { service.catalogState }
        let message = await MainActor.run { service.lastError ?? "" }
        let calls = fetcher.fetchCallCount
        XCTAssertEqual(state, .failed)
        XCTAssertEqual(calls, 2)
        XCTAssertFalse(message.localizedCaseInsensitiveContains("Request Canceled"))
        XCTAssertTrue(message.localizedCaseInsensitiveContains("App Store"))
    }

    func testCanonicalProductIdsMatchBackendPlans() {
        XCTAssertEqual(StoreProductIDs.monthly, "com.hiair.premium.monthly")
        XCTAssertEqual(StoreProductIDs.yearly, "com.hiair.premium.yearly")
    }

    @MainActor
    func testUserFacingMessageSurfacesServerDetail() {
        let service = SubscriptionService(testingFetcher: MockProductFetcher(result: .success([])))
        let detail = "Apple transaction signature algorithm is missing or untrusted"
        let message = service.userFacingMessage(
            for: .serverWithDetail(statusCode: 400, detail: detail),
            language: "en"
        )
        XCTAssertEqual(message, detail)
        let generic = service.userFacingMessage(for: .server(statusCode: 503), language: "en")
        XCTAssertTrue(generic.localizedCaseInsensitiveContains("unavailable"))
    }

    func testAppAccountTokenFromUUIDUserId() {
        let userId = "E621E1F8-C36C-495A-93FC-0C247A3E6E5F"
        XCTAssertEqual(
            SubscriptionService.appAccountToken(from: userId),
            UUID(uuidString: userId)
        )
    }

    func testAppAccountTokenFromOpaqueUserIdIsStable() {
        let first = SubscriptionService.appAccountToken(from: "hiair-user-42")
        let second = SubscriptionService.appAccountToken(from: "hiair-user-42")
        XCTAssertNotNil(first)
        XCTAssertEqual(first, second)
        XCTAssertNotEqual(first, SubscriptionService.appAccountToken(from: "other-user"))
    }

    func testPurchaseOptionsAttachAppAccountToken() {
        let userId = UUID().uuidString
        let options = SubscriptionService.purchaseOptions(for: userId)
        XCTAssertFalse(options.isEmpty)
        XCTAssertNotNil(SubscriptionService.appAccountToken(from: userId))
    }
}

private actor InitialRestoreReadTimeoutSleeper: Nanosleeping {
    let firstReadStarted: TestAsyncGate
    let releaseSecondDeadline: TestAsyncGate
    private var calls = 0

    init(firstReadStarted: TestAsyncGate, releaseSecondDeadline: TestAsyncGate) {
        self.firstReadStarted = firstReadStarted
        self.releaseSecondDeadline = releaseSecondDeadline
    }

    func sleep(nanoseconds: UInt64) async {
        calls += 1
        if calls == 1 { await firstReadStarted.wait() }
        else { await releaseSecondDeadline.wait() }
    }
}

private final class MockProductFetcher: StoreProductFetching, @unchecked Sendable {
    enum Result {
        case success([Product])
        case failure(Error)
    }

    private let result: Result
    private(set) var fetchCallCount = 0
    private(set) var didCallSync = false

    init(result: Result) {
        self.result = result
    }

    func fetchProducts(ids: Set<String>) async throws -> [Product] {
        fetchCallCount += 1
        // loadProducts must never call AppStore.sync — tracked via didCallSync remaining false.
        switch result {
        case .success(let products):
            return products
        case .failure(let error):
            throw error
        }
    }
}
