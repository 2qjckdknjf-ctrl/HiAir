import XCTest
@testable import HiAir

/// Deterministic `URLProtocol` capture for production `SupabaseAuthService` HTTP shape.
private final class AuthLogoutURLProtocol: URLProtocol, @unchecked Sendable {
    struct CapturedRequest: Sendable {
        let method: String?
        let url: URL?
        let authorization: String?
        let apiKey: String?
        let contentType: String?
        let body: Data?
    }

    nonisolated(unsafe) static var requests: [CapturedRequest] = []
    nonisolated(unsafe) static var statusCode: Int = 204
    nonisolated(unsafe) static var failWithError: Error?

    nonisolated static func reset(statusCode: Int = 204, failWithError: Error? = nil) {
        requests = []
        self.statusCode = statusCode
        self.failWithError = failWithError
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let body = request.httpBody
            ?? request.httpBodyStream.flatMap { stream -> Data? in
                let data = NSMutableData()
                let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: 1024)
                defer { buffer.deallocate() }
                stream.open()
                while stream.hasBytesAvailable {
                    let read = stream.read(buffer, maxLength: 1024)
                    if read > 0 {
                        data.append(buffer, length: read)
                    } else {
                        break
                    }
                }
                stream.close()
                return data as Data
            }
        Self.requests.append(
            CapturedRequest(
                method: request.httpMethod,
                url: request.url,
                authorization: request.value(forHTTPHeaderField: "Authorization"),
                apiKey: request.value(forHTTPHeaderField: "apikey"),
                contentType: request.value(forHTTPHeaderField: "Content-Type"),
                body: body
            )
        )
        if let failWithError = Self.failWithError {
            client?.urlProtocol(self, didFailWithError: failWithError)
            return
        }
        let url = request.url ?? URL(string: "https://example.invalid/auth/v1/logout")!
        let response = HTTPURLResponse(
            url: url,
            statusCode: Self.statusCode,
            httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("{}".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

final class SupabaseAuthLogoutTransportTests: XCTestCase {
    private let baseURL = URL(string: "https://auth.test.hiair.invalid")!
    private let anonKey = "test-anon-key"

    @MainActor
    private func makeService() -> SupabaseAuthService {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [AuthLogoutURLProtocol.self]
        let session = URLSession(configuration: config)
        return SupabaseAuthService(
            urlSession: session,
            supabaseURL: baseURL,
            anonKey: anonKey
        )
    }

    override func setUp() {
        super.setUp()
        AuthLogoutURLProtocol.reset()
    }

    override func tearDown() {
        AuthLogoutURLProtocol.reset()
        APIClient.setAuthState(nil)
        super.tearDown()
    }

    @MainActor
    func testRevokeRemoteSessionPostsExactLogoutContract() async {
        let service = makeService()
        await service.revokeRemoteSession(accessToken: "captured-original-token")

        XCTAssertEqual(AuthLogoutURLProtocol.requests.count, 1)
        let req = AuthLogoutURLProtocol.requests[0]
        XCTAssertEqual(req.method, "POST")
        XCTAssertEqual(req.url?.path, "/auth/v1/logout")
        XCTAssertEqual(req.url?.host, baseURL.host)
        XCTAssertEqual(req.authorization, "Bearer captured-original-token")
        XCTAssertEqual(req.apiKey, anonKey)
        XCTAssertEqual(req.contentType, "application/json")
        let body = try! JSONSerialization.jsonObject(with: req.body ?? Data()) as? [String: Any]
        XCTAssertEqual(body?.count, 0)
    }

    @MainActor
    func testRevokeRemoteSessionBlankTokenMakesZeroRequests() async {
        let service = makeService()
        await service.revokeRemoteSession(accessToken: "   ")
        await service.revokeRemoteSession(accessToken: "")
        XCTAssertEqual(AuthLogoutURLProtocol.requests.count, 0)
    }

    @MainActor
    func testRevokeRemoteSessionHTTPFailureDoesNotPostNilSessionOrRestoreAuth() async {
        AuthLogoutURLProtocol.reset(statusCode: 503)
        let service = makeService()
        APIClient.setAuthState(
            APIClient.AuthState(userId: "user-b", accessToken: "bearer-b", refreshToken: "refresh-b")
        )

        var nilPosts = 0
        let observer = NotificationCenter.default.addObserver(
            forName: SupabaseAuthService.sessionDidChange,
            object: nil,
            queue: nil
        ) { note in
            if note.object == nil { nilPosts += 1 }
        }
        defer { NotificationCenter.default.removeObserver(observer) }

        await service.revokeRemoteSession(accessToken: "captured-a")

        XCTAssertEqual(AuthLogoutURLProtocol.requests.count, 1)
        XCTAssertEqual(AuthLogoutURLProtocol.requests[0].authorization, "Bearer captured-a")
        XCTAssertEqual(nilPosts, 0)
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")
        XCTAssertEqual(APIClient.getAuthState()?.userId, "user-b")
    }

    @MainActor
    func testRevokeRemoteSessionNetworkFailureDoesNotPostNilOrRestoreAuth() async {
        AuthLogoutURLProtocol.reset(failWithError: URLError(.notConnectedToInternet))
        let service = makeService()
        APIClient.setAuthState(
            APIClient.AuthState(userId: "user-b", accessToken: "bearer-b", refreshToken: "refresh-b")
        )

        var nilPosts = 0
        let observer = NotificationCenter.default.addObserver(
            forName: SupabaseAuthService.sessionDidChange,
            object: nil,
            queue: nil
        ) { note in
            if note.object == nil { nilPosts += 1 }
        }
        defer { NotificationCenter.default.removeObserver(observer) }

        await service.revokeRemoteSession(accessToken: "captured-a")

        XCTAssertEqual(AuthLogoutURLProtocol.requests.count, 1)
        XCTAssertEqual(nilPosts, 0)
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "bearer-b")
    }

    @MainActor
    func testStandaloneSignOutClearsGlobalThenRevokesCapturedBearerWithoutNilBroadcast() async {
        let service = makeService()
        APIClient.setAuthState(
            APIClient.AuthState(userId: "user-a", accessToken: "bearer-a", refreshToken: "refresh-a")
        )

        var nilPosts = 0
        let observer = NotificationCenter.default.addObserver(
            forName: SupabaseAuthService.sessionDidChange,
            object: nil,
            queue: nil
        ) { note in
            if note.object == nil { nilPosts += 1 }
        }
        defer { NotificationCenter.default.removeObserver(observer) }

        await service.signOut()

        XCTAssertNil(APIClient.getAuthState())
        XCTAssertEqual(AuthLogoutURLProtocol.requests.count, 1)
        XCTAssertEqual(AuthLogoutURLProtocol.requests[0].method, "POST")
        XCTAssertEqual(AuthLogoutURLProtocol.requests[0].url?.path, "/auth/v1/logout")
        XCTAssertEqual(AuthLogoutURLProtocol.requests[0].authorization, "Bearer bearer-a")
        XCTAssertEqual(AuthLogoutURLProtocol.requests[0].apiKey, anonKey)
        XCTAssertEqual(nilPosts, 0)
    }

    @MainActor
    func testStandaloneSignOutWithNoGlobalAuthMakesZeroRequestsAndNoNilBroadcast() async {
        let service = makeService()
        APIClient.setAuthState(nil)

        var nilPosts = 0
        let observer = NotificationCenter.default.addObserver(
            forName: SupabaseAuthService.sessionDidChange,
            object: nil,
            queue: nil
        ) { note in
            if note.object == nil { nilPosts += 1 }
        }
        defer { NotificationCenter.default.removeObserver(observer) }

        await service.signOut()

        XCTAssertEqual(AuthLogoutURLProtocol.requests.count, 0)
        XCTAssertEqual(nilPosts, 0)
        XCTAssertNil(APIClient.getAuthState())
    }
}

// MARK: - Account-bound refresh regressions (all transport stays inside URLProtocol)

private final class AuthRefreshRaceURLProtocol: URLProtocol, @unchecked Sendable {
    private static let lock = NSLock()
    nonisolated(unsafe) private static var handlers: [String: (AuthRefreshRaceURLProtocol) -> Void] = [:]
    private let completionLock = NSLock()
    private var finished = false

    static func install(hosts: [String], handler: ((AuthRefreshRaceURLProtocol) -> Void)?) {
        lock.lock()
        defer { lock.unlock() }
        for host in hosts { handlers[host] = handler }
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        Self.lock.lock()
        let handler = (request.url?.host).flatMap { Self.handlers[$0] }
        Self.lock.unlock()
        guard let handler else {
            fail(URLError(.resourceUnavailable))
            return
        }
        handler(self)
    }

    private func claimCompletion() -> Bool {
        completionLock.lock()
        defer { completionLock.unlock() }
        guard !finished else { return false }
        finished = true
        return true
    }

    func complete(status: Int, body: Data = Data("{}".utf8)) {
        guard claimCompletion() else { return }
        let response = HTTPURLResponse(
            url: request.url!, statusCode: status, httpVersion: "HTTP/1.1",
            headerFields: ["Content-Type": "application/json"]
        )!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: body)
        client?.urlProtocolDidFinishLoading(self)
    }

    func fail(_ error: Error) {
        guard claimCompletion() else { return }
        client?.urlProtocol(self, didFailWithError: error)
    }

    override func stopLoading() { _ = claimCompletion() }
}

private final class AuthRefreshRaceHarness: @unchecked Sendable {
    let api: APIClient
    let auth: SupabaseAuthService
    let notificationCenter = NotificationCenter()
    let firstDeleteStarted = XCTestExpectation(description: "first delete reached transport")
    let refreshStarted = XCTestExpectation(description: "refresh reached transport")
    private let session: URLSession
    private let hosts: [String]
    private let lock = NSLock()
    private var capturedDeletes: [URLRequest] = []
    private var capturedRefreshes: [URLRequest] = []
    private var pendingDelete: AuthRefreshRaceURLProtocol?
    private var pendingRefresh: AuthRefreshRaceURLProtocol?
    private var shouldHoldRefresh = false
    private var closed = false

    var deletes: [URLRequest] {
        lock.lock()
        defer { lock.unlock() }
        return capturedDeletes
    }

    var refreshes: [URLRequest] {
        lock.lock()
        defer { lock.unlock() }
        return capturedRefreshes
    }

    var holdRefresh: Bool {
        get {
            lock.lock()
            defer { lock.unlock() }
            return shouldHoldRefresh
        }
        set {
            lock.lock()
            shouldHoldRefresh = newValue
            lock.unlock()
        }
    }

    @MainActor
    init() {
        let identifier = UUID().uuidString.lowercased()
        let apiHost = "api.\(identifier).hiair.invalid"
        let authHost = "auth.\(identifier).hiair.invalid"
        hosts = [apiHost, authHost]
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [AuthRefreshRaceURLProtocol.self]
        session = URLSession(configuration: configuration)
        auth = SupabaseAuthService(
            urlSession: session,
            supabaseURL: URL(string: "https://\(authHost)")!,
            anonKey: "test-anon-key",
            notificationCenter: notificationCenter
        )
        api = APIClient(
            baseURL: URL(string: "https://\(apiHost)")!,
            session: session,
            authService: auth
        )
        AuthRefreshRaceURLProtocol.install(hosts: hosts) { [weak self] transport in
            guard let self else {
                transport.fail(URLError(.cancelled))
                return
            }
            self.receive(transport)
        }
    }

    private func receive(_ transport: AuthRefreshRaceURLProtocol) {
        lock.lock()
        guard !closed else {
            lock.unlock()
            transport.fail(URLError(.cancelled))
            return
        }
        if transport.request.url?.path == "/api/v1/health/data" {
            capturedDeletes.append(transport.request)
            let first = capturedDeletes.count == 1
            if first {
                pendingDelete = transport
            }
            lock.unlock()
            // The barrier proves entry into URLProtocol, with the held response
            // already installed. No unrelated MainActor work is part of it.
            if first {
                firstDeleteStarted.fulfill()
            } else {
                transport.complete(status: 204)
            }
        } else if transport.request.url?.path == "/auth/v1/token" {
            capturedRefreshes.append(transport.request)
            guard pendingRefresh == nil else {
                lock.unlock()
                XCTFail("Unexpected second held refresh")
                transport.fail(URLError(.badServerResponse))
                return
            }
            pendingRefresh = transport
            let held = shouldHoldRefresh
            lock.unlock()
            refreshStarted.fulfill()
            if !held { finishRefresh() }
        } else {
            lock.unlock()
            XCTFail("Unexpected test transport path")
            transport.complete(status: 500)
        }
    }

    func rejectFirstDelete() {
        finishFirstDelete(status: 401)
    }

    func finishFirstDelete(status: Int) {
        lock.lock()
        let transport = pendingDelete
        pendingDelete = nil
        lock.unlock()
        transport?.complete(status: status)
    }

    func finishRefresh(status: Int = 200, userId: String = "user-a") {
        let payload: [String: Any] = [
            "user": ["id": userId, "email": "a@example.com"],
            "access_token": "refreshed-a", "refresh_token": "rotated-refresh-a",
        ]
        let body = try! JSONSerialization.data(withJSONObject: payload)
        lock.lock()
        let transport = pendingRefresh
        pendingRefresh = nil
        lock.unlock()
        transport?.complete(status: status, body: body)
    }

    func tearDown() {
        lock.lock()
        closed = true
        let pending = [pendingDelete, pendingRefresh].compactMap { $0 }
        pendingDelete = nil
        pendingRefresh = nil
        lock.unlock()
        AuthRefreshRaceURLProtocol.install(hosts: hosts, handler: nil)
        for transport in pending { transport.fail(URLError(.cancelled)) }
        session.invalidateAndCancel()
    }
}

final class APIClientAuthRefreshIsolationTests: XCTestCase {
    private let accountA = APIClient.AuthState(userId: "user-a", accessToken: "bearer-a", refreshToken: "refresh-a")
    private let accountB = APIClient.AuthState(userId: "user-b", accessToken: "bearer-b", refreshToken: "refresh-b")

    @MainActor
    override func tearDown() async throws {
        APIClient.setAuthState(nil)
        APIClient.setAuthInvalidatedHandler(nil)
        try await super.tearDown()
    }

    @MainActor
    private func waitForTransport<Value: Sendable>(
        _ expectation: XCTestExpectation,
        operation: Task<Value, Error>,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async -> Bool {
        let result = await XCTWaiter.fulfillment(of: [expectation], timeout: 2)
        guard result == .completed else {
            XCTFail("Required transport did not start within 2 seconds: \(expectation.expectationDescription)", file: file, line: line)
            operation.cancel()
            _ = await operation.result
            return false
        }
        return true
    }

    @MainActor
    private func assertDelayedUnauthorizedCannotChangeSession(_ replacement: APIClient.AuthState, relogin: Bool = false) async {
        let harness = AuthRefreshRaceHarness()
        defer { harness.tearDown() }
        APIClient.setAuthState(accountA)
        var invalidations = 0
        APIClient.setAuthInvalidatedHandler { _ in invalidations += 1 }
        let deletion = Task {
            try await harness.api.deleteHealthData(userId: accountA.userId, accessToken: accountA.accessToken)
        }
        guard await waitForTransport(harness.firstDeleteStarted, operation: deletion) else { return }
        if relogin { APIClient.setAuthState(nil) }
        APIClient.setAuthState(replacement)
        harness.rejectFirstDelete()
        do {
            try await deletion.value
            XCTFail("The old request must keep its original 401")
        } catch {}
        XCTAssertEqual(harness.deletes.count, 1)
        XCTAssertEqual(harness.deletes.first?.value(forHTTPHeaderField: "Authorization"), "Bearer bearer-a")
        XCTAssertTrue(harness.refreshes.isEmpty, "An old request must not refresh the replacement session")
        XCTAssertEqual(APIClient.getAuthState(), replacement)
        XCTAssertEqual(invalidations, 0)
    }

    @MainActor
    func testDelayedDelete401CannotRetryUsingAccountB() async {
        await assertDelayedUnauthorizedCannotChangeSession(accountB)
    }

    @MainActor
    func testDelayedDelete401CannotInvalidateAccountBWithoutRefreshToken() async {
        await assertDelayedUnauthorizedCannotChangeSession(
            APIClient.AuthState(userId: "user-b", accessToken: "bearer-b", refreshToken: "")
        )
    }

    @MainActor
    func testDelayedDelete401CannotCrossLogoutAndLoginOfSameAccount() async {
        // Reusing the exact same token values still represents a new session lifetime.
        await assertDelayedUnauthorizedCannotChangeSession(accountA, relogin: true)
    }

    @MainActor
    func testRefreshResponseFromAIsDiscardedAfterBLogin() async throws {
        let harness = AuthRefreshRaceHarness()
        defer { harness.tearDown() }
        harness.holdRefresh = true
        APIClient.setAuthState(accountA)
        var sessionPosts = 0
        let observer = harness.notificationCenter.addObserver(
            forName: SupabaseAuthService.sessionDidChange, object: nil, queue: nil
        ) { _ in sessionPosts += 1 }
        defer { harness.notificationCenter.removeObserver(observer) }
        let refresh = Task { try await harness.auth.refreshSession() }
        guard await waitForTransport(harness.refreshStarted, operation: refresh) else { return }
        APIClient.setAuthState(accountB)
        harness.finishRefresh()
        let result = try await refresh.value
        XCTAssertNil(result)
        XCTAssertEqual(sessionPosts, 0)
        XCTAssertEqual(APIClient.getAuthState(), accountB)
    }

    @MainActor
    func testRefreshResponseCannotCrossSameAccountRelogin() async throws {
        let harness = AuthRefreshRaceHarness()
        defer { harness.tearDown() }
        harness.holdRefresh = true
        APIClient.setAuthState(accountA)
        let refresh = Task { try await harness.auth.refreshSession() }
        guard await waitForTransport(harness.refreshStarted, operation: refresh) else { return }
        APIClient.setAuthState(nil)
        APIClient.setAuthState(accountA)
        harness.finishRefresh()
        let result = try await refresh.value
        XCTAssertEqual(harness.refreshes.count, 1)
        XCTAssertNil(result)
        XCTAssertEqual(APIClient.getAuthState(), accountA)
    }

    @MainActor
    func testLegitimateRefreshRetriesDeleteWithRefreshedOwnersToken() async throws {
        let harness = AuthRefreshRaceHarness()
        defer { harness.tearDown() }
        APIClient.setAuthState(accountA)
        let originalSnapshot = APIClient.getAuthSnapshot()
        var sessionPosts = 0
        let observer = harness.notificationCenter.addObserver(
            forName: SupabaseAuthService.sessionDidChange, object: nil, queue: nil
        ) { _ in sessionPosts += 1 }
        defer { harness.notificationCenter.removeObserver(observer) }
        let deletion = Task {
            try await harness.api.deleteHealthData(userId: accountA.userId, accessToken: accountA.accessToken)
        }
        guard await waitForTransport(harness.firstDeleteStarted, operation: deletion) else { return }
        harness.rejectFirstDelete()
        try await deletion.value
        XCTAssertEqual(harness.refreshes.count, 1)
        XCTAssertEqual(harness.deletes.map { $0.value(forHTTPHeaderField: "Authorization") }, ["Bearer bearer-a", "Bearer refreshed-a"])
        XCTAssertEqual(APIClient.getAuthState()?.userId, accountA.userId)
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "refreshed-a")
        XCTAssertEqual(APIClient.getAuthState()?.refreshToken, "rotated-refresh-a")
        XCTAssertEqual(APIClient.getAuthSnapshot().generation, originalSnapshot.generation)
        XCTAssertEqual(sessionPosts, 1)
    }

    @MainActor
    func testInjectedAuthServicePostsOnlyToItsOwnNotificationCenter() async throws {
        let harness = AuthRefreshRaceHarness()
        defer { harness.tearDown() }
        APIClient.setAuthState(accountA)
        var privatePosts = 0
        var defaultPosts = 0
        let privateObserver = harness.notificationCenter.addObserver(
            forName: SupabaseAuthService.sessionDidChange, object: nil, queue: nil
        ) { _ in privatePosts += 1 }
        let defaultObserver = NotificationCenter.default.addObserver(
            forName: SupabaseAuthService.sessionDidChange, object: nil, queue: nil
        ) { _ in defaultPosts += 1 }
        defer {
            harness.notificationCenter.removeObserver(privateObserver)
            NotificationCenter.default.removeObserver(defaultObserver)
        }

        let refreshed = try await harness.auth.refreshSession()

        XCTAssertEqual(refreshed?.accessToken, "refreshed-a")
        XCTAssertEqual(harness.refreshes.count, 1)
        XCTAssertEqual(privatePosts, 1, "The real service must still notify its own consumers")
        XCTAssertEqual(defaultPosts, 0, "A test service must not install fake credentials in the host app")
    }

    @MainActor
    func testOldTransportRemainsOwnedAfterNewHarnessRegistersAndCancelsIndependently() async throws {
        let older = AuthRefreshRaceHarness()
        let newer = AuthRefreshRaceHarness()
        defer {
            older.tearDown()
            newer.tearDown()
        }
        APIClient.setAuthState(accountA)
        // Start an older session's request after the newer handler is registered.
        let oldDeletion = Task {
            try await older.api.deleteHealthData(userId: accountA.userId, accessToken: accountA.accessToken)
        }
        guard await waitForTransport(older.firstDeleteStarted, operation: oldDeletion) else { return }
        XCTAssertEqual(older.deletes.count, 1)
        XCTAssertTrue(newer.deletes.isEmpty)

        let newDeletion = Task {
            try await newer.api.deleteHealthData(userId: accountA.userId, accessToken: accountA.accessToken)
        }
        guard await waitForTransport(newer.firstDeleteStarted, operation: newDeletion) else { return }
        older.tearDown()
        // Late completion/duplicate teardown cannot deliver a second response.
        older.finishFirstDelete(status: 204)
        do {
            try await oldDeletion.value
            XCTFail("Teardown must cancel the held request")
        } catch {
            XCTAssertEqual((error as? URLError)?.code, .cancelled)
        }
        XCTAssertEqual(APIClient.getAuthState(), accountA, "Transport cleanup does not reset another fixture's auth")
        newer.finishFirstDelete(status: 204)
        try await newDeletion.value
        XCTAssertEqual(newer.deletes.count, 1)
        XCTAssertTrue(newer.refreshes.isEmpty)
    }

    @MainActor
    func testDeleteRefreshInFlightCannotInstallOrRetryAfterBLogin() async {
        let harness = AuthRefreshRaceHarness()
        defer { harness.tearDown() }
        harness.holdRefresh = true
        APIClient.setAuthState(accountA)
        var invalidations = 0
        APIClient.setAuthInvalidatedHandler { _ in invalidations += 1 }
        let deletion = Task {
            try await harness.api.deleteHealthData(userId: accountA.userId, accessToken: accountA.accessToken)
        }
        guard await waitForTransport(harness.firstDeleteStarted, operation: deletion) else { return }
        harness.rejectFirstDelete()
        guard await waitForTransport(harness.refreshStarted, operation: deletion) else { return }
        APIClient.setAuthState(accountB)
        harness.finishRefresh()
        do {
            try await deletion.value
            XCTFail("The old deletion must not be retried")
        } catch {}
        XCTAssertEqual(harness.deletes.count, 1)
        XCTAssertEqual(APIClient.getAuthState(), accountB)
        XCTAssertEqual(invalidations, 0)
    }
}

extension APIClientAuthRefreshIsolationTests {
    @MainActor
    func testRefreshResponseWithForeignOwnerIsRejected() async throws {
        let harness = AuthRefreshRaceHarness()
        defer { harness.tearDown() }
        harness.holdRefresh = true
        APIClient.setAuthState(accountA)
        var sessionPosts = 0
        let observer = harness.notificationCenter.addObserver(
            forName: SupabaseAuthService.sessionDidChange, object: nil, queue: nil
        ) { _ in sessionPosts += 1 }
        defer { harness.notificationCenter.removeObserver(observer) }
        let refresh = Task { try await harness.auth.refreshSession() }
        guard await waitForTransport(harness.refreshStarted, operation: refresh) else { return }
        harness.finishRefresh(userId: accountB.userId)
        let result = try await refresh.value
        XCTAssertNil(result)
        XCTAssertEqual(APIClient.getAuthState(), accountA)
        XCTAssertEqual(sessionPosts, 0)
    }

    @MainActor
    func testOwnedUnauthorizedWithoutRefreshTokenStillInvalidatesItsSession() async {
        let harness = AuthRefreshRaceHarness()
        defer { harness.tearDown() }
        let state = APIClient.AuthState(userId: "user-a", accessToken: "bearer-a", refreshToken: "")
        APIClient.setAuthState(state)
        var invalidatedSnapshots: [APIClient.AuthSnapshot] = []
        APIClient.setAuthInvalidatedHandler { invalidatedSnapshots.append($0) }
        let deletion = Task {
            try await harness.api.deleteHealthData(userId: state.userId, accessToken: state.accessToken)
        }
        guard await waitForTransport(harness.firstDeleteStarted, operation: deletion) else { return }
        harness.rejectFirstDelete()
        do {
            try await deletion.value
            XCTFail("The owned request must keep its 401")
        } catch {}
        XCTAssertNil(APIClient.getAuthState())
        XCTAssertEqual(invalidatedSnapshots.count, 1)
        XCTAssertEqual(invalidatedSnapshots.first, APIClient.getAuthSnapshot())
        XCTAssertEqual(harness.deletes.count, 1)
        XCTAssertTrue(harness.refreshes.isEmpty)
    }
}

extension APIClientAuthRefreshIsolationTests {
    @MainActor
    func testCallerWithEarlierBearerCanRetryAfterSameSessionAlreadyRotated() async throws {
        let harness = AuthRefreshRaceHarness()
        defer { harness.tearDown() }
        APIClient.setAuthState(accountA)
        let refreshed = SupabaseAuthSession(
            userId: accountA.userId, email: "a@example.com",
            accessToken: "refreshed-a", refreshToken: "rotated-a"
        )
        _ = try XCTUnwrap(APIClient.installRefreshedSession(refreshed, ifCurrent: APIClient.getAuthSnapshot()))
        // Settings may still hold A1 when the global session already holds A2.
        let deletion = Task {
            try await harness.api.deleteHealthData(userId: accountA.userId, accessToken: accountA.accessToken)
        }
        guard await waitForTransport(harness.firstDeleteStarted, operation: deletion) else { return }
        harness.rejectFirstDelete()
        try await deletion.value
        XCTAssertTrue(harness.refreshes.isEmpty, "A newer token from this login is already available")
        XCTAssertEqual(harness.deletes.map { $0.value(forHTTPHeaderField: "Authorization") }, ["Bearer bearer-a", "Bearer refreshed-a"])
        XCTAssertEqual(APIClient.getAuthState()?.accessToken, "refreshed-a")
    }

    @MainActor
    func testEarlierBearersAreNotEligibleAfterAnotherAccountLogsIn() async throws {
        let harness = AuthRefreshRaceHarness()
        defer { harness.tearDown() }
        APIClient.setAuthState(accountA)
        let refreshed = SupabaseAuthSession(
            userId: accountA.userId, email: "a@example.com",
            accessToken: "refreshed-a", refreshToken: "rotated-a"
        )
        _ = try XCTUnwrap(APIClient.installRefreshedSession(refreshed, ifCurrent: APIClient.getAuthSnapshot()))
        APIClient.setAuthState(nil)
        APIClient.setAuthState(accountB)
        let deletion = Task {
            try await harness.api.deleteHealthData(userId: accountA.userId, accessToken: accountA.accessToken)
        }
        guard await waitForTransport(harness.firstDeleteStarted, operation: deletion) else { return }
        harness.rejectFirstDelete()
        do {
            try await deletion.value
            XCTFail("A previous login's bearer must never authorize a retry")
        } catch {}
        XCTAssertTrue(harness.refreshes.isEmpty)
        XCTAssertEqual(harness.deletes.count, 1)
        XCTAssertEqual(APIClient.getAuthState(), accountB)
    }
}
