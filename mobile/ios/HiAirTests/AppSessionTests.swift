import CoreLocation
import XCTest
@testable import HiAir

@MainActor
private final class ImmediateLocationStub: LocationProviding {
    var authorizationStatus: CLAuthorizationStatus = .authorizedWhenInUse
    var serviceState: LocationServiceState = .authorized
    var fetchCalls = 0

    func refreshAuthorizationStatus() {}
    func requestWhenInUseAuthorization() {}
    func openAppSettings() {}

    func fetchCurrentLocation() async throws -> CLLocation {
        fetchCalls += 1
        return CLLocation(latitude: 41.3874, longitude: 2.1686)
    }
}

final class AppSessionTests: XCTestCase {
    @MainActor
    override func tearDown() async throws {
        // Drain any AppSession instances created in the last test by forcing
        // deterministic observer/task teardown via a throwaway session pattern:
        // individual tests call cancelLifecycleForTests on their locals below.
        APIClient.setAuthInvalidatedHandler(nil)
        try await super.tearDown()
    }

    func testLocalizationFallbackUsesKeyForUnknownValue() {
        let value = HiAirL10n.t("non.existing.key", lang: "ru")
        XCTAssertEqual(value, "non.existing.key")
    }

    @MainActor
    func testAppSessionLogoutClearsAuthState() {
        let session = AppSession()
        session.userId = "user-1"
        session.accessToken = "access-token"
        session.refreshToken = "refresh-token"
        session.profileId = "profile-1"
        session.authNotice = "notice"
        session.isPremium = true

        session.logout()
        session.cancelLifecycleForTests()

        XCTAssertEqual(session.userId, "")
        XCTAssertEqual(session.accessToken, "")
        XCTAssertEqual(session.refreshToken, "")
        XCTAssertEqual(session.profileId, "")
        XCTAssertEqual(session.authNotice, "")
        XCTAssertFalse(session.isPremium)
    }

    @MainActor
    func testApplyEntitlementUnlocksPremium() {
        let session = AppSession()
        session.cancelLifecycleForTests()
        let entitlement = UserEntitlementResponse(
            userId: "user-1",
            plan: "premium",
            isPremium: true,
            maxProfiles: 6,
            extendedForecastEnabled: true,
            customAlertsEnabled: true,
            exportReportsEnabled: true,
            advancedInsightsEnabled: true
        )
        session.applyEntitlement(entitlement)
        XCTAssertTrue(session.isPremium)
        session.applyEntitlement(nil)
        XCTAssertFalse(session.isPremium)
    }

    @MainActor
    func testAppSessionFinishOnboardingSetsFlag() {
        let session = AppSession()
        session.cancelLifecycleForTests()
        session.onboardingCompleted = false
        session.checklistHidden = true

        session.finishOnboarding()

        XCTAssertTrue(session.onboardingCompleted)
        XCTAssertFalse(session.checklistHidden)
    }

    @MainActor
    func testPrepareSessionSingleFlightReturnsConsistentResult() async {
        let session = AppSession()
        session.cancelLifecycleForTests()
        session.userId = "user-prepare"
        // No access token → profile bootstrap skips network.
        session.accessToken = ""
        // Valid coords → skip device location bootstrap path.
        session.latitude = 41.3874
        session.longitude = 2.1686
        let location = ImmediateLocationStub()
        async let first = session.prepareSessionForDataFetch(locationService: location)
        async let second = session.prepareSessionForDataFetch(locationService: location)
        let a = await first
        let b = await second
        XCTAssertEqual(a.profileReady, b.profileReady)
        XCTAssertEqual(a.locationReady, b.locationReady)
        XCTAssertEqual(location.fetchCalls, 0)
    }

    @MainActor
    func testHasValidLocationRejectsNullIsland() {
        let session = AppSession()
        session.cancelLifecycleForTests()
        session.latitude = 0
        session.longitude = 0
        XCTAssertFalse(session.hasValidLocation)
        session.latitude = 41.39
        session.longitude = 2.17
        XCTAssertTrue(session.hasValidLocation)
    }
}

// MARK: - Logout remote revoke regressions (no real network)

@MainActor
private final class RecordingRemoteSessionRevoker: AuthRemoteSessionRevoking {
    private(set) var revokedTokens: [String] = []
    private(set) var revokeCallCount: Int = 0
    private var holdContinuation: CheckedContinuation<Void, Never>?
    private(set) var isHolding = false
    var holdBeforeRecord = false

    func revokeRemoteSession(accessToken: String) async {
        if holdBeforeRecord {
            await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
                isHolding = true
                holdContinuation = cont
            }
            isHolding = false
            holdContinuation = nil
        }
        revokeCallCount += 1
        revokedTokens.append(accessToken)
    }

    func waitUntilHolding(maxAttempts: Int = 400) async -> Bool {
        for _ in 0..<maxAttempts {
            if isHolding { return true }
            await Task.yield()
            try? await Task.sleep(nanoseconds: 2_000_000)
        }
        return isHolding
    }

    func releaseHold() {
        guard let cont = holdContinuation else { return }
        holdContinuation = nil
        cont.resume()
    }
}

/// Isolated in-memory credentials + UserDefaults + ownership for durable-store relaunch proofs.
/// Uses `InMemorySessionCredentialStore` so proofs stay deterministic under
/// `CODE_SIGNING_ALLOWED=NO` (real SecItem may silently reject unsigned writes).
@MainActor
private final class IsolatedSessionDurableHarness {
    let suiteName: String
    let defaults: UserDefaults
    let credentials: InMemorySessionCredentialStore
    let ownership: SessionDurableOwnership
    private var sessions: [AppSession] = []

    init() {
        suiteName = "hiair.tests.session.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        self.defaults = defaults
        credentials = InMemorySessionCredentialStore()
        ownership = SessionDurableOwnership()
    }

    func makeSession(revoker: (any AuthRemoteSessionRevoking)? = nil) -> AppSession {
        let session = AppSession(
            remoteSessionRevoker: revoker,
            defaults: defaults,
            credentials: credentials,
            durableOwnership: ownership
        )
        session.cancelLifecycleForTests()
        sessions.append(session)
        return session
    }

    func tearDown() {
        // Live test sessions keep tokens in memory and can persist them back onto
        // the shared APIClient after a later test logs out.
        for session in sessions.reversed() {
            if !(session.userId.isEmpty && session.accessToken.isEmpty) {
                session.logout()
            }
            session.cancelLifecycleForTests()
        }
        sessions.removeAll()
        credentials.removeAll()
        defaults.removePersistentDomain(forName: suiteName)
    }

    func peekAuth() -> (userId: String?, email: String?, access: String?, refresh: String?) {
        (
            credentials.getString(forKey: "session.userId"),
            credentials.getString(forKey: "session.email"),
            credentials.getString(forKey: "session.accessToken"),
            credentials.getString(forKey: "session.refreshToken")
        )
    }
}

final class AppSessionLogoutRemoteRevokeTests: XCTestCase {
    @MainActor
    override func tearDown() async throws {
        APIClient.setAuthState(nil)
        APIClient.setAuthInvalidatedHandler(nil)
        try await super.tearDown()
    }

    @MainActor
    private func installLocalSession(
        _ session: AppSession,
        userId: String,
        accessToken: String,
        refreshToken: String = "refresh",
        email: String = ""
    ) {
        session.installAuthSession(
            SupabaseAuthSession(
                userId: userId,
                email: email.isEmpty ? "\(userId)@example.com" : email,
                accessToken: accessToken,
                refreshToken: refreshToken
            )
        )
        APIClient.setAuthState(
            APIClient.AuthState(
                userId: userId,
                accessToken: accessToken,
                refreshToken: refreshToken
            )
        )
    }

    @MainActor
    func testLogoutRemovesOnlyOwnersVerificationHistory() async throws {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let session = harness.makeSession(revoker: RecordingRemoteSessionRevoker())
        installLocalSession(session, userId: "user-a", accessToken: "bearer-a")
        let url = try XCTUnwrap(FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first)
            .appendingPathComponent("subscription-verification.json")
        defer { try? FileManager.default.removeItem(at: url) }
        let history = [["ownerId": "user-a", "transactionId": "a"], ["ownerId": "user-b", "transactionId": "b"]]
        try JSONSerialization.data(withJSONObject: history).write(to: url)
        session.logout()
        let remaining = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [[String: String]])
        XCTAssertEqual(remaining, [["ownerId": "user-b", "transactionId": "b"]])
        XCTAssertNil(APIClient.getAuthState()) // Late verification cannot pass the current-owner guard.
        SubscriptionDiagnostics.clearVerificationHistory(ownerId: "user-b")
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
        await session.awaitRemoteRevokeForTests()
    }

    @MainActor
    func testLogoutCapturesTokenClearsLocalAndRevokesExactlyOnce() async {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let revoker = RecordingRemoteSessionRevoker()
        let session = harness.makeSession(revoker: revoker)
        installLocalSession(session, userId: "user-a", accessToken: "bearer-a")
        session.isPremium = true

        session.logout()

        XCTAssertEqual(session.userId, "")
        XCTAssertEqual(session.accessToken, "")
        XCTAssertNil(APIClient.getAuthState())
        XCTAssertFalse(session.isPremium)
        let peeked = harness.peekAuth()
        XCTAssertNil(peeked.userId)
        XCTAssertNil(peeked.access)
        XCTAssertNil(peeked.refresh)

        await session.awaitRemoteRevokeForTests()
        XCTAssertEqual(revoker.revokeCallCount, 1)
        XCTAssertEqual(revoker.revokedTokens, ["bearer-a"])
    }

    @MainActor
    func testLogoutWithoutTokenSkipsNetworkAndDoesNotPostNilSession() async {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let revoker = RecordingRemoteSessionRevoker()
        let session = harness.makeSession(revoker: revoker)
        APIClient.setAuthState(nil)
        session.userId = "ghost"
        session.accessToken = ""
        session.refreshToken = ""

        var nilPosts = 0
        let observer = NotificationCenter.default.addObserver(
            forName: SupabaseAuthService.sessionDidChange,
            object: nil,
            queue: nil
        ) { note in
            if note.object == nil {
                nilPosts += 1
            }
        }
        defer { NotificationCenter.default.removeObserver(observer) }

        session.logout()
        await session.awaitRemoteRevokeForTests()

        XCTAssertEqual(revoker.revokeCallCount, 0)
        XCTAssertEqual(nilPosts, 0)
        XCTAssertEqual(session.userId, "")
    }

    @MainActor
    func testLateRemoteRevokeAfterAccountBLoginDoesNotClearAccountB() async {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let revoker = RecordingRemoteSessionRevoker()
        revoker.holdBeforeRecord = true
        let session = harness.makeSession(revoker: revoker)
        installLocalSession(session, userId: "user-a", accessToken: "bearer-a")

        session.logout()
        XCTAssertNil(APIClient.getAuthState())
        let holding = await revoker.waitUntilHolding()
        XCTAssertTrue(holding)

        // Account B signs in while A's remote revoke is still in flight.
        let accountB = SupabaseAuthSession(
            userId: "user-b",
            email: "b@example.com",
            accessToken: "bearer-b",
            refreshToken: "refresh-b"
        )
        session.installAuthSession(accountB)
        APIClient.setAuthState(
            APIClient.AuthState(
                userId: "user-b",
                accessToken: "bearer-b",
                refreshToken: "refresh-b"
            )
        )
        XCTAssertEqual(session.userId, "user-b")
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")

        revoker.releaseHold()
        await session.awaitRemoteRevokeForTests()

        XCTAssertEqual(revoker.revokedTokens, ["bearer-a"])
        XCTAssertEqual(session.userId, "user-b")
        XCTAssertEqual(session.accessToken, "bearer-b")
        XCTAssertEqual(APIClient.getAuthState()?.userId, "user-b")
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")
        let peeked = harness.peekAuth()
        XCTAssertEqual(peeked.userId, "user-b")
        XCTAssertEqual(peeked.access, "bearer-b")
        XCTAssertEqual(peeked.refresh, "refresh-b")
    }

    @MainActor
    func testRepeatedLogoutDoesNotDuplicateRemoteRevokeOrTouchNewAccount() async {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let revoker = RecordingRemoteSessionRevoker()
        revoker.holdBeforeRecord = true
        let session = harness.makeSession(revoker: revoker)
        installLocalSession(session, userId: "user-a", accessToken: "bearer-a")

        session.logout()
        let holding = await revoker.waitUntilHolding()
        XCTAssertTrue(holding)
        session.logout()
        session.logout()
        XCTAssertEqual(revoker.revokeCallCount, 0, "still held — at most one in-flight")

        revoker.releaseHold()
        await session.awaitRemoteRevokeForTests()
        XCTAssertEqual(revoker.revokeCallCount, 1)
        XCTAssertEqual(revoker.revokedTokens, ["bearer-a"])

        revoker.holdBeforeRecord = false
        installLocalSession(session, userId: "user-b", accessToken: "bearer-b")
        session.logout()
        session.logout()
        await session.awaitRemoteRevokeForTests()

        XCTAssertEqual(revoker.revokeCallCount, 2)
        XCTAssertEqual(revoker.revokedTokens, ["bearer-a", "bearer-b"])
        XCTAssertEqual(session.userId, "")
        XCTAssertNil(APIClient.getAuthState())
        let peeked = harness.peekAuth()
        XCTAssertNil(peeked.userId)
        XCTAssertNil(peeked.access)
    }

    @MainActor
    func testLogoutAlwaysClearsSharedHealthKitWithoutBypass() async {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let revoker = RecordingRemoteSessionRevoker()
        let session = harness.makeSession(revoker: revoker)
        installLocalSession(session, userId: "user-a", accessToken: "bearer-a")
        UserDefaults.standard.set(true, forKey: "hiair.health.consentPersisted.user-a")
        UserDefaults.standard.set(true, forKey: "hiair.health.authorizationCompleted.user-a")
        HealthKitService.shared.prepareForUnitTests()
        HealthKitService.shared.seedDurableConsentMarkersForTests(userId: "user-a")
        HealthKitService.shared.bindAccount(userId: "user-a")
        XCTAssertEqual(HealthKitService.shared.connectionState, .connected)

        session.logout()
        await session.awaitRemoteRevokeForTests()

        XCTAssertEqual(HealthKitService.shared.connectionState, .notConnected)
        XCTAssertTrue(HealthKitService.shared.boundUserId.isEmpty)
        XCTAssertEqual(revoker.revokeCallCount, 1)
    }

    @MainActor
    func testStaleSessionLogoutRevokesOnlyLocalAAndPreservesGlobalAccountB() async {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let revoker = RecordingRemoteSessionRevoker()
        revoker.holdBeforeRecord = true

        let sessionA = harness.makeSession(revoker: revoker)
        installLocalSession(sessionA, userId: "user-a", accessToken: "bearer-a", refreshToken: "refresh-a")
        sessionA.isPremium = true

        // Newer AppSession B claims the same durable store and installs account B.
        let sessionB = harness.makeSession(revoker: revoker)
        installLocalSession(
            sessionB,
            userId: "user-b",
            accessToken: "bearer-b",
            refreshToken: "refresh-b",
            email: "b@example.com"
        )
        XCTAssertEqual(APIClient.getAuthState()?.userId, "user-b")
        XCTAssertEqual(harness.peekAuth().access, "bearer-b")

        sessionA.logout()

        XCTAssertEqual(sessionA.userId, "")
        XCTAssertEqual(sessionA.accessToken, "")
        XCTAssertFalse(sessionA.isPremium)
        XCTAssertEqual(APIClient.getAuthState()?.userId, "user-b")
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")
        XCTAssertEqual(harness.peekAuth().userId, "user-b")
        XCTAssertEqual(harness.peekAuth().access, "bearer-b")
        XCTAssertEqual(harness.peekAuth().refresh, "refresh-b")

        let holding = await revoker.waitUntilHolding()
        XCTAssertTrue(holding)
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")

        revoker.releaseHold()
        await sessionA.awaitRemoteRevokeForTests()

        XCTAssertEqual(revoker.revokeCallCount, 1)
        XCTAssertEqual(revoker.revokedTokens, ["bearer-a"])
        XCTAssertEqual(APIClient.getAuthState()?.userId, "user-b")
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")
        XCTAssertEqual(APIClient.getAuthState()?.refreshToken, "refresh-b")
        XCTAssertEqual(harness.peekAuth().userId, "user-b")
        XCTAssertEqual(harness.peekAuth().email, "b@example.com")
        XCTAssertEqual(harness.peekAuth().access, "bearer-b")
        XCTAssertEqual(harness.peekAuth().refresh, "refresh-b")
    }

    @MainActor
    func testStaleLogoutPreservesDurableBAcrossRelaunchAndAccountScopedFields() async {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let revoker = RecordingRemoteSessionRevoker()

        let sessionA = harness.makeSession(revoker: revoker)
        installLocalSession(
            sessionA,
            userId: "user-a",
            accessToken: "bearer-a",
            refreshToken: "refresh-a",
            email: "a@example.com"
        )
        sessionA.profileId = "profile-a"
        sessionA.persona = "asthma"
        sessionA.latitude = 1.0
        sessionA.longitude = 2.0
        sessionA.checklistCompletedItems = ["item-a"]
        sessionA.preferredLanguage = "en"

        // B installed through real AppSession persistence path on the same store.
        let sessionB = harness.makeSession(revoker: revoker)
        installLocalSession(
            sessionB,
            userId: "user-b",
            accessToken: "bearer-b",
            refreshToken: "refresh-b",
            email: "b@example.com"
        )
        sessionB.profileId = "profile-b"
        sessionB.persona = "runner"
        sessionB.latitude = 41.39
        sessionB.longitude = 2.16
        sessionB.locationSource = .device
        sessionB.checklistCompletedItems = ["item-b"]
        sessionB.preferredLanguage = "es"

        XCTAssertEqual(harness.peekAuth().userId, "user-b")
        XCTAssertEqual(harness.defaults.string(forKey: "session.profileId"), "profile-b")
        XCTAssertEqual(harness.defaults.string(forKey: "session.persona"), "runner")
        XCTAssertEqual(harness.defaults.double(forKey: "session.latitude"), 41.39, accuracy: 0.0001)
        XCTAssertEqual(harness.defaults.stringArray(forKey: "session.checklistCompletedItems"), ["item-b"])
        XCTAssertEqual(harness.defaults.string(forKey: "session.preferredLanguage"), "es")

        // Stale A still holds A in memory; logout must not wipe B durable state.
        XCTAssertEqual(sessionA.userId, "user-a")
        sessionA.logout()
        await sessionA.awaitRemoteRevokeForTests()

        XCTAssertEqual(revoker.revokedTokens, ["bearer-a"])
        XCTAssertEqual(APIClient.getAuthState()?.userId, "user-b")
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")
        XCTAssertEqual(harness.peekAuth().userId, "user-b")
        XCTAssertEqual(harness.peekAuth().email, "b@example.com")
        XCTAssertEqual(harness.peekAuth().access, "bearer-b")
        XCTAssertEqual(harness.peekAuth().refresh, "refresh-b")
        XCTAssertEqual(harness.defaults.string(forKey: "session.profileId"), "profile-b")
        XCTAssertEqual(harness.defaults.string(forKey: "session.persona"), "runner")
        XCTAssertEqual(harness.defaults.double(forKey: "session.latitude"), 41.39, accuracy: 0.0001)
        XCTAssertEqual(harness.defaults.double(forKey: "session.longitude"), 2.16, accuracy: 0.0001)
        XCTAssertEqual(harness.defaults.stringArray(forKey: "session.checklistCompletedItems"), ["item-b"])
        XCTAssertEqual(harness.defaults.string(forKey: "session.preferredLanguage"), "es")
        XCTAssertEqual(sessionB.userId, "user-b")
        XCTAssertEqual(sessionB.profileId, "profile-b")

        // Fresh AppSession (relaunch) restores B intact from durable store.
        APIClient.setAuthState(nil)
        let relaunched = harness.makeSession(revoker: revoker)
        XCTAssertEqual(relaunched.userId, "user-b")
        XCTAssertEqual(relaunched.email, "b@example.com")
        XCTAssertEqual(relaunched.accessToken, "bearer-b")
        XCTAssertEqual(relaunched.refreshToken, "refresh-b")
        XCTAssertEqual(relaunched.profileId, "profile-b")
        XCTAssertEqual(relaunched.persona, "runner")
        XCTAssertEqual(relaunched.latitude, 41.39, accuracy: 0.0001)
        XCTAssertEqual(relaunched.longitude, 2.16, accuracy: 0.0001)
        XCTAssertEqual(relaunched.checklistCompletedItems, ["item-b"])
        XCTAssertEqual(relaunched.preferredLanguage, "es")
        XCTAssertEqual(APIClient.getAuthState()?.userId, "user-b")
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")
        XCTAssertEqual(APIClient.getAuthState()?.refreshToken, "refresh-b")
    }

    @MainActor
    func testOwningLogoutDeletesDurableCredentialsAndFreshSessionIsUnauthenticated() async {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let revoker = RecordingRemoteSessionRevoker()
        let session = harness.makeSession(revoker: revoker)
        installLocalSession(
            session,
            userId: "user-a",
            accessToken: "bearer-a",
            refreshToken: "refresh-a",
            email: "a@example.com"
        )
        session.profileId = "profile-a"
        session.latitude = 10
        session.longitude = 20

        XCTAssertEqual(harness.peekAuth().userId, "user-a")

        session.logout()
        await session.awaitRemoteRevokeForTests()

        XCTAssertEqual(revoker.revokedTokens, ["bearer-a"])
        XCTAssertNil(APIClient.getAuthState())
        let peeked = harness.peekAuth()
        XCTAssertNil(peeked.userId)
        XCTAssertNil(peeked.email)
        XCTAssertNil(peeked.access)
        XCTAssertNil(peeked.refresh)
        XCTAssertNil(harness.defaults.string(forKey: "session.profileId"))
        XCTAssertEqual(harness.defaults.double(forKey: "session.latitude"), 0.0, accuracy: 0.0001)

        let fresh = harness.makeSession(revoker: revoker)
        XCTAssertEqual(fresh.userId, "")
        XCTAssertEqual(fresh.accessToken, "")
        XCTAssertEqual(fresh.refreshToken, "")
        XCTAssertEqual(fresh.email, "")
        XCTAssertEqual(fresh.profileId, "")
        XCTAssertNil(APIClient.getAuthState())
    }

    @MainActor
    func testInstallAuthSessionTransfersDurableOwnershipAndStaleALosesMutationRights() async {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let revoker = RecordingRemoteSessionRevoker()

        let sessionA = harness.makeSession(revoker: revoker)
        installLocalSession(
            sessionA,
            userId: "user-a",
            accessToken: "bearer-a",
            refreshToken: "refresh-a",
            email: "a@example.com"
        )
        sessionA.profileId = "profile-a"
        sessionA.persona = "asthma"
        let generationAfterA = harness.ownership.generation
        XCTAssertEqual(harness.ownership.ownerUserId, "user-a")
        XCTAssertEqual(harness.peekAuth().userId, "user-a")
        XCTAssertEqual(harness.peekAuth().access, "bearer-a")

        // Newer authenticated account B claims durable ownership via installAuthSession.
        let sessionB = harness.makeSession(revoker: revoker)
        installLocalSession(
            sessionB,
            userId: "user-b",
            accessToken: "bearer-b",
            refreshToken: "refresh-b",
            email: "b@example.com"
        )
        sessionB.profileId = "profile-b"
        sessionB.persona = "runner"

        XCTAssertGreaterThan(harness.ownership.generation, generationAfterA)
        XCTAssertEqual(harness.ownership.ownerUserId, "user-b")
        XCTAssertEqual(harness.peekAuth().userId, "user-b")
        XCTAssertEqual(harness.peekAuth().access, "bearer-b")
        XCTAssertEqual(harness.defaults.string(forKey: "session.profileId"), "profile-b")
        XCTAssertEqual(harness.defaults.string(forKey: "session.persona"), "runner")

        // Stale A still has A credentials in memory but must not mutate durable B.
        XCTAssertEqual(sessionA.userId, "user-a")
        sessionA.profileId = "profile-stolen"
        sessionA.persona = "child"
        sessionA.accessToken = "bearer-stolen"
        sessionA.refreshToken = "refresh-stolen"
        sessionA.email = "stolen@example.com"

        XCTAssertEqual(harness.ownership.ownerUserId, "user-b")
        XCTAssertEqual(harness.peekAuth().userId, "user-b")
        XCTAssertEqual(harness.peekAuth().email, "b@example.com")
        XCTAssertEqual(harness.peekAuth().access, "bearer-b")
        XCTAssertEqual(harness.peekAuth().refresh, "refresh-b")
        XCTAssertEqual(harness.defaults.string(forKey: "session.profileId"), "profile-b")
        XCTAssertEqual(harness.defaults.string(forKey: "session.persona"), "runner")
        XCTAssertEqual(APIClient.getAuthState()?.userId, "user-b")
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")
    }
}

extension AppSessionLogoutRemoteRevokeTests {
    @MainActor
    func testQueuedRefreshDeliveryCannotReplaceNewAccount() async throws {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let session = harness.makeSession(revoker: RecordingRemoteSessionRevoker())
        installLocalSession(session, userId: "user-a", accessToken: "bearer-a", refreshToken: "refresh-a")
        let refreshedA = SupabaseAuthSession(
            userId: "user-a", email: "a@example.com", accessToken: "refreshed-a", refreshToken: "rotated-a"
        )
        let snapshot = try XCTUnwrap(APIClient.installRefreshedSession(refreshedA, ifCurrent: APIClient.getAuthSnapshot()))
        // Exercise a delivery queued before B using the production consumer.
        // No suspension occurs until B is installed, so delivery is deterministically late.
        let queuedDelivery = Task { @MainActor in
            session.receiveAuthSessionChange(refreshedA, ifCurrent: snapshot)
        }
        installLocalSession(session, userId: "user-b", accessToken: "bearer-b", refreshToken: "refresh-b")
        let accepted = await queuedDelivery.value
        XCTAssertFalse(accepted)
        XCTAssertEqual(session.userId, "user-b")
        XCTAssertEqual(session.accessToken, "bearer-b")
        XCTAssertEqual(harness.peekAuth().userId, "user-b")
        XCTAssertEqual(harness.peekAuth().access, "bearer-b")
        XCTAssertEqual(APIClient.getAuthState()?.userId, "user-b")
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")
    }

    @MainActor
    func testQueuedAuthInvalidationCannotExpireNewAccount() async {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let session = harness.makeSession(revoker: RecordingRemoteSessionRevoker())
        installLocalSession(session, userId: "user-a", accessToken: "bearer-a", refreshToken: "refresh-a")
        APIClient.setAuthState(nil)
        let invalidatedSnapshot = APIClient.getAuthSnapshot()
        let queuedInvalidation = Task { @MainActor in
            session.expireSessionAfterAuthFailure(ifCurrent: invalidatedSnapshot)
        }
        installLocalSession(session, userId: "user-b", accessToken: "bearer-b", refreshToken: "refresh-b")
        await queuedInvalidation.value
        XCTAssertEqual(session.userId, "user-b")
        XCTAssertEqual(session.accessToken, "bearer-b")
        XCTAssertEqual(session.authNotice, "")
        XCTAssertEqual(harness.peekAuth().userId, "user-b")
        XCTAssertEqual(harness.peekAuth().access, "bearer-b")
        XCTAssertEqual(APIClient.getAuthState()?.userId, "user-b")
    }

    @MainActor
    func testInstallingRefreshedCredentialsDoesNotChangeSessionGeneration() throws {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let session = harness.makeSession(revoker: RecordingRemoteSessionRevoker())
        installLocalSession(session, userId: "user-a", accessToken: "bearer-a", refreshToken: "refresh-a")
        let originalSnapshot = APIClient.getAuthSnapshot()
        let refreshed = SupabaseAuthSession(
            userId: "user-a", email: "a@example.com", accessToken: "refreshed-a", refreshToken: "rotated-a"
        )
        let refreshedSnapshot = try XCTUnwrap(APIClient.installRefreshedSession(refreshed, ifCurrent: originalSnapshot))
        session.installAuthSession(refreshed)
        XCTAssertEqual(APIClient.getAuthSnapshot(), refreshedSnapshot)
        XCTAssertEqual(refreshedSnapshot.generation, originalSnapshot.generation)
        XCTAssertEqual(harness.peekAuth().access, "refreshed-a")
        XCTAssertEqual(harness.peekAuth().refresh, "rotated-a")
        session.logout()
        session.cancelLifecycleForTests()
    }
}

private final class SessionNotificationNoNetworkProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        client?.urlProtocol(self, didFailWithError: URLError(.cancelled))
    }
    override func stopLoading() {}
}

extension AppSessionLogoutRemoteRevokeTests {
    @MainActor
    func testRefreshNotificationPersistsNewTokensBeforeUnrelatedUIPersist() throws {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [SessionNotificationNoNetworkProtocol.self]
        let api = APIClient(
            baseURL: URL(string: "https://api.test.hiair.invalid")!,
            session: URLSession(configuration: configuration)
        )
        let session = AppSession(
            remoteSessionRevoker: RecordingRemoteSessionRevoker(),
            defaults: harness.defaults, credentials: harness.credentials,
            durableOwnership: harness.ownership, apiClient: api
        )
        defer {
            if !(session.userId.isEmpty && session.accessToken.isEmpty) {
                session.logout()
            }
            session.cancelLifecycleForTests()
            APIClient.setAuthState(nil)
        }
        installLocalSession(session, userId: "user-a", accessToken: "bearer-a", refreshToken: "refresh-a")
        let refreshed = SupabaseAuthSession(
            userId: "user-a", email: "a@example.com", accessToken: "refreshed-a", refreshToken: "rotated-a"
        )
        let snapshot = try XCTUnwrap(APIClient.installRefreshedSession(refreshed, ifCurrent: APIClient.getAuthSnapshot()))
        NotificationCenter.default.post(
            name: SupabaseAuthService.sessionDidChange, object: refreshed,
            userInfo: [SupabaseAuthService.authSnapshotKey: snapshot]
        )
        // No await: the UI write follows notification posting in the same actor turn.
        session.preferredLanguage = "en"
        XCTAssertEqual(session.accessToken, "refreshed-a")
        XCTAssertEqual(session.refreshToken, "rotated-a")
        XCTAssertEqual(harness.peekAuth().access, "refreshed-a")
        XCTAssertEqual(harness.peekAuth().refresh, "rotated-a")
        XCTAssertEqual(APIClient.getAuthSnapshot(), snapshot)
    }

    /// Regression: a refresh `sessionDidChange` must not leave a live host/test
    /// session that later reinstalls `refreshed-a` after an owning logout.
    @MainActor
    func testRefreshNotificationLeftoverCannotRestoreAuthAfterLaterLogout() async throws {
        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [SessionNotificationNoNetworkProtocol.self]
        let api = APIClient(
            baseURL: URL(string: "https://api.test.hiair.invalid")!,
            session: URLSession(configuration: configuration)
        )
        let session = AppSession(
            remoteSessionRevoker: RecordingRemoteSessionRevoker(),
            defaults: harness.defaults, credentials: harness.credentials,
            durableOwnership: harness.ownership, apiClient: api
        )
        defer {
            if !(session.userId.isEmpty && session.accessToken.isEmpty) {
                session.logout()
            }
            session.cancelLifecycleForTests()
            APIClient.setAuthState(nil)
        }
        installLocalSession(session, userId: "user-a", accessToken: "bearer-a", refreshToken: "refresh-a")
        let refreshed = SupabaseAuthSession(
            userId: "user-a", email: "a@example.com", accessToken: "refreshed-a", refreshToken: "rotated-a"
        )
        let snapshot = try XCTUnwrap(APIClient.installRefreshedSession(refreshed, ifCurrent: APIClient.getAuthSnapshot()))
        NotificationCenter.default.post(
            name: SupabaseAuthService.sessionDidChange, object: refreshed,
            userInfo: [SupabaseAuthService.authSnapshotKey: snapshot]
        )
        session.preferredLanguage = "en"
        XCTAssertEqual(session.accessToken, "refreshed-a")
        session.logout()
        session.cancelLifecycleForTests()
        APIClient.setAuthState(nil)

        let laterHarness = IsolatedSessionDurableHarness()
        defer { laterHarness.tearDown() }
        let later = laterHarness.makeSession(revoker: RecordingRemoteSessionRevoker())
        installLocalSession(later, userId: "user-a", accessToken: "bearer-a")
        later.logout()
        await later.awaitRemoteRevokeForTests()
        installLocalSession(later, userId: "user-b", accessToken: "bearer-b")
        later.logout()
        await later.awaitRemoteRevokeForTests()

        // Host/test leftover persist is asynchronous; the baseline failure landed
        // a few milliseconds after owning logout cleared APIClient.
        for _ in 0..<40 {
            if APIClient.getAuthState() != nil { break }
            await Task.yield()
            try await Task.sleep(nanoseconds: 5_000_000)
        }

        XCTAssertEqual(later.userId, "")
        XCTAssertNil(
            APIClient.getAuthState(),
            "leftover refresh session must not reinstall global auth after logout"
        )
        XCTAssertNil(laterHarness.peekAuth().userId)
        XCTAssertNil(laterHarness.peekAuth().access)
    }

    /// Regression: unit-test host isolation must stop a leftover host session
    /// from restoring stale credentials onto APIClient. Isolation must not call
    /// production logout, remote revoke, or durable account wipe.
    @MainActor
    func testUnitTestHostIsolationPreventsStaleCredentialRestoreWithoutLogout() {
        XCTAssertTrue(UITestBootstrap.isUnitTesting)
        XCTAssertFalse(UITestBootstrap.isUITesting)

        let harness = IsolatedSessionDurableHarness()
        defer { harness.tearDown() }
        let revoker = RecordingRemoteSessionRevoker()
        let host = AppSession(
            remoteSessionRevoker: revoker,
            defaults: harness.defaults,
            credentials: harness.credentials,
            durableOwnership: harness.ownership
        )
        defer {
            if !(host.userId.isEmpty && host.accessToken.isEmpty) {
                host.logout()
            }
            host.cancelLifecycleForTests()
            APIClient.setAuthState(nil)
        }

        installLocalSession(host, userId: "host-user", accessToken: "host-access", refreshToken: "host-refresh")
        XCTAssertEqual(harness.peekAuth().userId, "host-user")
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "host-access")

        UITestBootstrap.isolateHostSessionForUnitTests(host)
        APIClient.setAuthState(nil)
        host.preferredLanguage = host.preferredLanguage == "en" ? "es" : "en"

        XCTAssertNil(
            APIClient.getAuthState(),
            "isolated host session must not restore stale credentials onto APIClient"
        )
        XCTAssertEqual(revoker.revokeCallCount, 0, "unit-test isolation must not remote-revoke")
        XCTAssertEqual(harness.peekAuth().userId, "host-user", "isolation must not wipe durable account storage")
        XCTAssertEqual(harness.peekAuth().access, "host-access")
    }
}
