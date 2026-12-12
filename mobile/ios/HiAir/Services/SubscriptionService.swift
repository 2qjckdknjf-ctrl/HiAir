import CryptoKit
import Foundation
import StoreKit
import UIKit

extension Notification.Name {
    static let subscriptionEntitlementDidUpdate = Notification.Name("SubscriptionService.entitlementDidUpdate")
}

@MainActor
final class SubscriptionService: ObservableObject {
    static let shared = SubscriptionService()

    static nonisolated var monthlyProductId: String { StoreProductIDs.monthly }
    static nonisolated var yearlyProductId: String { StoreProductIDs.yearly }

    @Published private(set) var products: [Product] = []
    @Published private(set) var catalogState: PaywallCatalogState = .idle
    @Published private(set) var isLoading = false
    @Published private(set) var isPurchaseInProgress = false
    /// True only while the system StoreKit confirmation sheet is presented.
    /// Backend verify / AppStore.sync keep `isPurchaseInProgress` without trapping the paywall UI.
    @Published private(set) var isSystemPurchaseSheetActive = false
    @Published private(set) var lastRestoreVerifiedTransactionCount = 0
    enum RestorePhase: String {
        case idle, readingStore, awaitingApple, verifyingAccess

        var messageKey: String? {
            switch self {
            case .idle: return nil
            case .readingStore: return "paywall.restoring"
            case .awaitingApple: return "paywall.restore_apple_signin"
            case .verifyingAccess: return "paywall.restore_verifying"
            }
        }
    }
    @Published private(set) var restorePhase: RestorePhase = .idle
    @Published private(set) var restoreOwnerId = ""
    @Published var lastError: String?

    private var updatesTask: Task<Void, Never>?
    private var loadTask: Task<Void, Never>?
    private var purchaseGuard = PurchaseSingleFlightGuard()
    private var processedTransactionIds = Set<UInt64>()
    private let apiClient = APIClient.live()
    private let productFetcher: any StoreProductFetching

    private init(productFetcher: any StoreProductFetching = AppStoreProductFetcher()) {
        self.productFetcher = productFetcher
        updatesTask = Task { await listenForTransactionUpdates() }
    }

    /// Test seam — do not use in production UI.
    init(testingFetcher: any StoreProductFetching) {
        self.productFetcher = testingFetcher
        updatesTask = nil
    }

    deinit {
        updatesTask?.cancel()
        loadTask?.cancel()
    }

    var monthlyProduct: Product? {
        products.first { $0.id == StoreProductIDs.monthly }
    }

    var yearlyProduct: Product? {
        products.first { $0.id == StoreProductIDs.yearly }
    }

    /// Device diagnostic: fetch products without purchasing. Safe fields only.
    func probeProducts() async -> (count: Int, ids: [String], monthlyPrice: Bool, yearlyPrice: Bool, errorDomain: String?, errorCode: Int?) {
        do {
            let loaded = try await productFetcher.fetchProducts(ids: StoreProductIDs.all)
            let ids = loaded.map(\.id).sorted()
            SubscriptionDiagnostics.log(
                "products_probe_succeeded",
                productId: ids.joined(separator: ","),
                resultType: "count=\(loaded.count)"
            )
            return (
                count: loaded.count,
                ids: ids,
                monthlyPrice: loaded.contains { $0.id == StoreProductIDs.monthly && !$0.displayPrice.isEmpty },
                yearlyPrice: loaded.contains { $0.id == StoreProductIDs.yearly && !$0.displayPrice.isEmpty },
                errorDomain: nil,
                errorCode: nil
            )
        } catch {
            let ns = error as NSError
            SubscriptionDiagnostics.log(
                "products_probe_failed",
                errorDomain: ns.domain,
                errorCode: ns.code
            )
            return (0, [], false, false, ns.domain, ns.code)
        }
    }

    func showManageSubscriptions() async {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        if let scene {
            do {
                try await AppStore.showManageSubscriptions(in: scene)
                return
            } catch {
                SubscriptionDiagnostics.log(
                    "manage_subscriptions_failed",
                    errorDomain: (error as NSError).domain,
                    errorCode: (error as NSError).code
                )
            }
        }
        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            await UIApplication.shared.open(url)
        }
    }

    func loadProducts(maxAttempts: Int = 2) {
        if isPurchaseInProgress {
            SubscriptionDiagnostics.log("products_load_skipped_purchase_in_progress")
            return
        }
        if let loadTask, !loadTask.isCancelled {
            SubscriptionDiagnostics.log("products_load_skipped_already_running")
            return
        }
        // Unstructured task owned by the service — not cancelled by SwiftUI view lifetime.
        loadTask = Task { await performLoadProducts(maxAttempts: maxAttempts) }
    }

    func loadProductsAndWait(maxAttempts: Int = 2) async {
        loadProducts(maxAttempts: maxAttempts)
        await loadTask?.value
    }

    private func performLoadProducts(maxAttempts: Int) async {
        guard !isPurchaseInProgress else { return }
        isLoading = true
        catalogState = .loading
        lastError = nil
        defer {
            isLoading = false
            loadTask = nil
        }

        let requested = StoreProductIDs.sorted.joined(separator: ",")
        SubscriptionDiagnostics.log("products_load_started", productId: requested)
        SubscriptionDiagnostics.log("products_requested", productId: requested)
        await logStorefrontIfAvailable()

        for attempt in 1...maxAttempts {
            guard !isPurchaseInProgress else { return }
            do {
                let loaded = try await productFetcher.fetchProducts(ids: StoreProductIDs.all)
                SubscriptionDiagnostics.log(
                    "returned_product_count",
                    resultType: "count=\(loaded.count)"
                )
                if !loaded.isEmpty {
                    products = loaded.sorted { $0.id < $1.id }
                    lastError = nil
                    catalogState = .loaded
                    let ids = loaded.map(\.id)
                    SubscriptionDiagnostics.log(
                        "products_load_succeeded",
                        productId: ids.joined(separator: ","),
                        resultType: "count=\(loaded.count)"
                    )
                    SubscriptionDiagnostics.log("returned_product_ids", productId: ids.joined(separator: ","))
                    if let monthly = monthlyProduct {
                        SubscriptionDiagnostics.log(
                            "monthly_product_available",
                            productId: StoreProductIDs.monthly,
                            pricePresent: !monthly.displayPrice.isEmpty
                        )
                        SubscriptionDiagnostics.log(
                            "monthly_price_available",
                            productId: StoreProductIDs.monthly,
                            pricePresent: !monthly.displayPrice.isEmpty
                        )
                    }
                    if let yearly = yearlyProduct {
                        SubscriptionDiagnostics.log(
                            "yearly_product_available",
                            productId: StoreProductIDs.yearly,
                            pricePresent: !yearly.displayPrice.isEmpty
                        )
                        SubscriptionDiagnostics.log(
                            "yearly_price_available",
                            productId: StoreProductIDs.yearly,
                            pricePresent: !yearly.displayPrice.isEmpty
                        )
                    }
                    SubscriptionDiagnostics.log("paywall_state_updated", resultType: "loaded")
                    return
                }
                products = []
                lastError = nil
                catalogState = .empty
                SubscriptionDiagnostics.log("products_load_empty", productId: requested, resultType: "count=0")
                SubscriptionDiagnostics.log("paywall_state_updated", resultType: "empty")
            } catch {
                let ns = error as NSError
                let cancelled = Self.isRequestCanceled(error)
                SubscriptionDiagnostics.log(
                    "products_load_failed",
                    productId: requested,
                    resultType: cancelled ? "request_canceled" : "error",
                    errorDomain: ns.domain,
                    errorCode: ns.code
                )
                if cancelled, attempt < maxAttempts {
                    let delayNs = UInt64(attempt) * 1_500_000_000
                    try? await Task.sleep(nanoseconds: delayNs)
                    continue
                }
                products = []
                lastError = Self.userFacingCatalogError(error)
                catalogState = .failed
                SubscriptionDiagnostics.log("paywall_state_updated", resultType: "failed")
            }

            if attempt < maxAttempts {
                let delayNs = UInt64(attempt) * 1_500_000_000
                try? await Task.sleep(nanoseconds: delayNs)
            }
        }

        if catalogState == .loading {
            catalogState = .failed
            lastError = lastError ?? HiAirL10n.t("paywall.products_unavailable", lang: Self.uiLanguage)
            SubscriptionDiagnostics.log("paywall_state_updated", resultType: "failed")
        }
    }

    private func logStorefrontIfAvailable() async {
        if let storefront = await Storefront.current {
            SubscriptionDiagnostics.log(
                "storefront_detected",
                resultType: storefront.countryCode
            )
        }
    }

    private static func isRequestCanceled(_ error: Error) -> Bool {
        if error is CancellationError { return true }
        let ns = error as NSError
        if ns.domain == NSURLErrorDomain && ns.code == NSURLErrorCancelled { return true }
        let message = ns.localizedDescription.lowercased()
        return message.contains("request canceled") || message.contains("request cancelled")
    }

    private static var uiLanguage: String {
        UserDefaults.standard.string(forKey: "session.preferredLanguage") ?? "ru"
    }

    private static func userFacingCatalogError(_ error: Error) -> String {
        let lang = uiLanguage
        if isRequestCanceled(error) {
            return HiAirL10n.t("paywall.products_unavailable", lang: lang)
        }
        let message = error.localizedDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        if message.isEmpty {
            return HiAirL10n.t("paywall.products_unavailable", lang: lang)
        }
        // Never surface raw "Request Canceled" as the primary empty-state copy.
        if message.lowercased().contains("request canceled") || message.lowercased().contains("request cancelled") {
            return HiAirL10n.t("paywall.products_unavailable", lang: lang)
        }
        return HiAirL10n.t("paywall.products_unavailable", lang: lang)
    }

    typealias StoreKitPurchase = @MainActor (Product, Set<Product.PurchaseOption>) async throws -> Product.PurchaseResult

    func purchase(
        _ product: Product,
        userId: String,
        accessToken: String,
        performPurchase: StoreKitPurchase? = nil
    ) async throws -> SubscriptionStatusResponse {
        guard purchaseGuard.begin() else {
            SubscriptionDiagnostics.log("purchase_request_skipped", productId: product.id, resultType: "already_in_progress")
            throw SubscriptionServiceError.purchaseInProgress
        }
        isPurchaseInProgress = true
        catalogState = .purchasing
        defer {
            purchaseGuard.end()
            isPurchaseInProgress = false
            if !products.isEmpty {
                catalogState = .loaded
            }
        }

        let correlationId = UUID().uuidString.prefix(8).lowercased()
        SubscriptionDiagnostics.log(
            "purchase_request_started",
            productId: product.id,
            correlationId: String(correlationId)
        )

        // Do not scan currentEntitlements before purchase — that path added multi-second
        // latency before the StoreKit sheet. Restore still uses syncVerifiedEntitlementsIfPresent.

        let result = try await purchaseConfirmed(
            product,
            userId: userId,
            performPurchase: performPurchase
        )
        switch result {
        case .success(let verification):
            switch verification {
            case .verified(let transaction):
                SubscriptionDiagnostics.log(
                    "purchase_result_success",
                    productId: product.id,
                    resultType: "verified",
                    verificationState: "verified",
                    correlationId: String(correlationId)
                )
                // Activating immediately after StoreKit verification (before backend).
                // Not permanent truth — pending until server confirms; terminal reject rolls back.
                let optimistic = UserEntitlementResponse(
                    userId: userId,
                    plan: product.id.contains("yearly") ? "yearly" : "monthly",
                    isPremium: true,
                    maxProfiles: 5,
                    extendedForecastEnabled: true,
                    customAlertsEnabled: true,
                    exportReportsEnabled: true,
                    advancedInsightsEnabled: true
                )
                NotificationCenter.default.post(
                    name: .subscriptionEntitlementDidUpdate,
                    object: optimistic,
                    userInfo: ["activationPending": true]
                )
                do {
                    return try await processVerifiedTransaction(
                        verification,
                        transaction: transaction,
                        userId: userId,
                        accessToken: accessToken,
                        correlationId: String(correlationId)
                    )
                } catch let error as APIError {
                    if Self.isTerminalSubscriptionRejection(error) {
                        NotificationCenter.default.post(
                            name: .subscriptionEntitlementDidUpdate,
                            object: nil,
                            userInfo: ["rollback": true, "userId": userId]
                        )
                    }
                    // Transient failures keep Activating + unfinished transaction for safe retry.
                    throw error
                }
            case .unverified(_, let error):
                SubscriptionDiagnostics.log(
                    "transaction_unverified",
                    productId: product.id,
                    errorDomain: (error as NSError).domain,
                    errorCode: (error as NSError).code,
                    correlationId: String(correlationId)
                )
                throw SubscriptionServiceError.verificationFailed
            }
        case .userCancelled:
            SubscriptionDiagnostics.log(
                "purchase_result_cancelled",
                productId: product.id,
                correlationId: String(correlationId)
            )
            throw SubscriptionServiceError.cancelled
        case .pending:
            SubscriptionDiagnostics.log(
                "purchase_result_pending",
                productId: product.id,
                correlationId: String(correlationId)
            )
            throw SubscriptionServiceError.pending
        @unknown default:
            SubscriptionDiagnostics.log(
                "purchase_result_failed",
                productId: product.id,
                resultType: "unknown",
                correlationId: String(correlationId)
            )
            throw SubscriptionServiceError.unknown
        }
    }

    /// Re-submit unfinished StoreKit transactions to HiAir verify without a new purchase sheet.
    /// Used when Apple succeeded but backend verify lagged / failed transiently.
    @discardableResult
    func retryUnfinishedActivations(
        userId: String,
        accessToken: String
    ) async throws -> SubscriptionStatusResponse? {
        guard purchaseGuard.begin() else {
            throw SubscriptionServiceError.purchaseInProgress
        }
        isPurchaseInProgress = true
        defer {
            purchaseGuard.end()
            isPurchaseInProgress = false
        }
        SubscriptionDiagnostics.log("unfinished_activation_retry_started")
        let latest = try await processUnfinishedTransactions(
            userId: userId,
            accessToken: accessToken,
            correlationId: "unfinished_retry",
            failFast: true
        )
        SubscriptionDiagnostics.log(
            "unfinished_activation_retry_finished",
            entitlementActive: latest?.entitlement?.isPremium == true
        )
        return latest
    }

    /// `Transaction.unfinished` is an open-ended stream. Bound only the enumeration window;
    /// already-started HiAir verifies must finish (slow backend is the recovery case).
    private func processUnfinishedTransactions(
        userId: String,
        accessToken: String,
        correlationId: String,
        failFast: Bool,
        drainNanoseconds: UInt64 = 800_000_000
    ) async throws -> SubscriptionStatusResponse? {
        final class DrainBox: @unchecked Sendable {
            var pending: [(VerificationResult<Transaction>, Transaction)] = []
        }
        let box = DrainBox()
        await withTaskGroup(of: Void.self) { group in
            group.addTask { @MainActor in
                for await result in Transaction.unfinished {
                    if Task.isCancelled { break }
                    guard case .verified(let transaction) = result else { continue }
                    guard StoreProductIDs.all.contains(transaction.productID) else {
                        await transaction.finish()
                        continue
                    }
                    box.pending.append((result, transaction))
                }
            }
            group.addTask {
                try? await Task.sleep(nanoseconds: drainNanoseconds)
            }
            _ = await group.next()
            group.cancelAll()
            await group.waitForAll()
        }

        var latest: SubscriptionStatusResponse?
        for (result, transaction) in box.pending {
            do {
                latest = try await processVerifiedTransaction(
                    result,
                    transaction: transaction,
                    userId: userId,
                    accessToken: accessToken,
                    correlationId: correlationId
                )
            } catch {
                if failFast { throw error }
            }
        }
        return latest
    }

    func restorePurchases(userId: String, accessToken: String) async throws -> SubscriptionStatusResponse {
        guard purchaseGuard.begin() else {
            throw SubscriptionServiceError.purchaseInProgress
        }
        isPurchaseInProgress = true
        restoreOwnerId = userId
        restorePhase = .readingStore
        defer {
            purchaseGuard.end()
            isPurchaseInProgress = false
            restorePhase = .idle
            restoreOwnerId = ""
        }

        SubscriptionDiagnostics.log("restore_started")
        lastRestoreVerifiedTransactionCount = 0
        let yielded = RestoreEntitlementYields()
        let signedTransactions = try await Self.collectRestoreEntitlements(
            current: {
                try Task.checkCancellation()
                yielded.reset()
                self.restorePhase = .readingStore
                return try await self.currentSignedEntitlements(into: yielded)
            },
            sync: {
                self.restorePhase = .awaitingApple
                SubscriptionDiagnostics.log("restore_store_sync_started")
                do {
                    try await AppStore.sync()
                    SubscriptionDiagnostics.log("restore_store_sync_succeeded")
                } catch {
                    let safe = error as NSError
                    SubscriptionDiagnostics.log("restore_store_sync_failed", errorDomain: safe.domain, errorCode: safe.code)
                    throw error
                }
            },
            partialResults: { yielded.snapshot() },
            ensureSession: {
                try Task.checkCancellation()
                guard APIClient.getAuthState()?.userId == userId else { throw CancellationError() }
            }
        )
        try Task.checkCancellation()
        guard APIClient.getAuthState()?.userId == userId else { throw CancellationError() }
        restorePhase = .verifyingAccess
        _ = try? await processUnfinishedTransactions(
            userId: userId,
            accessToken: accessToken,
            correlationId: "restore_unfinished",
            failFast: false
        )
        try Task.checkCancellation()
        guard APIClient.getAuthState()?.userId == userId else { throw CancellationError() }
        SubscriptionDiagnostics.log("restore_backend_started", resultType: "current_count=\(signedTransactions.count)")
        let response = try await apiClient.restoreSubscriptions(
            userId: userId,
            platform: "ios",
            iosSignedTransactions: signedTransactions,
            accessToken: accessToken
        )
        // Empty restore may return an existing backend entitlement. Only a
        // non-empty submitted JWS batch proves actual store reverification.
        lastRestoreVerifiedTransactionCount = signedTransactions.count
        SubscriptionDiagnostics.log(
            "restore_succeeded",
            entitlementActive: response.entitlement?.isPremium == true
        )
        return response
    }

    // StoreKit keeps current entitlements synchronized. Avoid an unnecessary
    // Apple sign-in prompt when a verified current transaction is already present.
    // Missing transactions still use explicit user-triggered sync; backend verifies
    // every JWS and remains the authority for ownership, expiry and revocation.
    static func collectRestoreEntitlements(
        current: @escaping @MainActor () async throws -> [String],
        sync: @escaping () async throws -> Void,
        readTimeoutNanoseconds: UInt64 = 8_000_000_000,
        syncTimeoutNanoseconds: UInt64 = 90_000_000_000,
        sleeper: any Nanosleeping = SystemNanosleeper(),
        partialResults: @escaping @Sendable () -> [String] = { [] },
        ensureSession: @escaping () async throws -> Void = { try Task.checkCancellation() }
    ) async throws -> [String] {
        // StoreKit can leave the initial entitlement sequence suspended indefinitely.
        // A timeout with no yielded JWS is unknown, never an empty/expired entitlement
        // or purchase success. JWS already emitted before the stall must still restore.
        // Explicit restore may then ask App Store to synchronize once.
        if let existing = try await readRestoreSnapshot(
            current,
            timeoutNanoseconds: readTimeoutNanoseconds,
            sleeper: sleeper,
            partialResults: partialResults
        ), !existing.isEmpty {
            return Array(Set(existing))
        }
        try await ensureSession()
        do {
            try await performAppleSync(
                sync,
                timeoutNanoseconds: syncTimeoutNanoseconds,
                sleeper: sleeper
            )
        } catch {
            throw mapAppleSyncFailure(error)
        }
        try await ensureSession()
        guard let refreshed = try await readRestoreSnapshot(
            current,
            timeoutNanoseconds: readTimeoutNanoseconds,
            sleeper: sleeper,
            partialResults: partialResults
        ) else {
            throw SubscriptionServiceError.restoreStoreUnavailable
        }
        return Array(Set(refreshed))
    }

    /// `AppStore.sync()` presents a system Apple ID sheet. Under XCTest Automation Mode
    /// that sheet frequently rejects password entry; without a deadline the restore
    /// button stays disabled indefinitely while the sheet is open or hung.
    private static func performAppleSync(
        _ sync: @escaping () async throws -> Void,
        timeoutNanoseconds: UInt64,
        sleeper: any Nanosleeping
    ) async throws {
        // `0` disables the deadline (unit tests that intentionally hang the post-sync
        // entitlement read while using an immediate sleeper for read timeouts).
        if timeoutNanoseconds == 0 {
            try await sync()
            return
        }
        let outcome = await HealthKitTimeoutRace.raceAsync(
            timeoutNanoseconds: timeoutNanoseconds,
            sleeper: sleeper
        ) {
            do {
                try await sync()
                return Result<Void, Error>.success(())
            } catch {
                return .failure(error)
            }
        }
        switch outcome {
        case .value(let result):
            try result.get()
        case .timedOut:
            SubscriptionDiagnostics.log("restore_store_sync_timed_out")
            throw SubscriptionServiceError.restoreAppleSignInTimedOut
        }
    }

    private static func mapAppleSyncFailure(_ error: Error) -> Error {
        if let mapped = error as? SubscriptionServiceError { return mapped }
        // Map Apple user-cancel before the generic "request canceled" heuristic —
        // StoreKitError.userCancelled localized text can contain "canceled" and would
        // otherwise be rethrown raw, skipping restoreAppleSignInCancelled UX.
        if isAppleUserCancelled(error) {
            return SubscriptionServiceError.restoreAppleSignInCancelled
        }
        if error is CancellationError || isRequestCanceled(error) { return error }
        let ns = error as NSError
        let domain = ns.domain.lowercased()
        let description = ns.localizedDescription.lowercased()
        if domain.contains("auth")
            || domain == "asderrordomain"
            || description.contains("sign in")
            || description.contains("authentication")
            || description.contains("password") {
            return SubscriptionServiceError.restoreAppleSignInFailed
        }
        return SubscriptionServiceError.restoreStoreUnavailable
    }

    private static func isAppleUserCancelled(_ error: Error) -> Bool {
        if let storeError = error as? StoreKitError, case .userCancelled = storeError {
            return true
        }
        let ns = error as NSError
        if ns.domain == SKError.errorDomain, ns.code == SKError.paymentCancelled.rawValue {
            return true
        }
        let text = (String(describing: error) + " " + ns.localizedDescription).lowercased()
        return text.contains("usercancelled")
            || text.contains("user cancelled")
            || text.contains("user canceled")
    }

    private static func readRestoreSnapshot(
        _ current: @escaping @MainActor () async throws -> [String],
        timeoutNanoseconds: UInt64,
        sleeper: any Nanosleeping,
        partialResults: @escaping @Sendable () -> [String]
    ) async throws -> [String]? {
        // Reuse the existing one-shot race: structured task groups would wait for
        // a non-cooperative StoreKit child even after its deadline. This reads only;
        // no late completion can verify a receipt or change entitlement state.
        let outcome = await HealthKitTimeoutRace.raceAsync(
            timeoutNanoseconds: timeoutNanoseconds, sleeper: sleeper
        ) {
            do { return Result<[String], Error>.success(try await current()) }
            catch { return .failure(error) }
        }
        try Task.checkCancellation()
        switch outcome {
        case .value(let result): return try result.get()
        case .timedOut:
            let partial = partialResults()
            SubscriptionDiagnostics.log(
                "restore_entitlement_read_timed_out",
                resultType: partial.isEmpty ? "empty" : "yielded=\(partial.count)"
            )
            return partial.isEmpty ? nil : partial
        }
    }

    private func currentSignedEntitlements(into yielded: RestoreEntitlementYields) async throws -> [String] {
        try Task.checkCancellation()
        var signed: [String] = []
        for await result in Transaction.currentEntitlements {
            try Task.checkCancellation()
            guard case .verified(let transaction) = result,
                  StoreProductIDs.all.contains(transaction.productID) else { continue }
            SubscriptionDiagnostics.recordVerification(transaction, ownerId: restoreOwnerId, outcome: "restore_current")
            if let value = try? signedTransactionString(from: result) {
                signed.append(value)
                yielded.yield(value)
            }
        }
        try Task.checkCancellation()
        return signed
    }

    func refreshEntitlement(userId: String, accessToken: String) async throws -> UserEntitlementResponse? {
        SubscriptionDiagnostics.log("entitlement_refresh_started")
        let status = try await apiClient.fetchMySubscription(userId: userId, accessToken: accessToken)
        SubscriptionDiagnostics.log(
            status.entitlement?.isPremium == true ? "entitlement_active" : "entitlement_inactive"
        )
        return status.entitlement
    }

    private func syncVerifiedEntitlementsIfPresent(
        userId: String,
        accessToken: String,
        correlationId: String
    ) async throws -> SubscriptionStatusResponse? {
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard StoreProductIDs.all.contains(transaction.productID) else { continue }
            guard !processedTransactionIds.contains(transaction.id) else { continue }
            SubscriptionDiagnostics.log(
                "existing_entitlement_detected",
                productId: transaction.productID,
                correlationId: correlationId
            )
            return try await processVerifiedTransaction(
                result,
                transaction: transaction,
                userId: userId,
                accessToken: accessToken,
                correlationId: correlationId
            )
        }
        return nil
    }

    private func processVerifiedTransaction(
        _ verification: VerificationResult<Transaction>,
        transaction: Transaction,
        userId: String,
        accessToken: String,
        correlationId: String
    ) async throws -> SubscriptionStatusResponse {
        if processedTransactionIds.contains(transaction.id) {
            SubscriptionDiagnostics.log(
                "transaction_already_processed",
                productId: transaction.productID,
                correlationId: correlationId
            )
            let status = try await apiClient.fetchMySubscription(userId: userId, accessToken: accessToken)
            return status
        }
        processedTransactionIds.insert(transaction.id)

        SubscriptionDiagnostics.log(
            "backend_verify_started",
            productId: transaction.productID,
            correlationId: correlationId
        )
        let signed = try signedTransactionString(from: verification)
        SubscriptionDiagnostics.recordVerification(transaction, ownerId: userId, outcome: "verifying")
        do {
            let response = try await apiClient.verifyIosSubscription(
                userId: userId,
                signedTransaction: signed,
                productId: transaction.productID,
                accessToken: accessToken
            )
            SubscriptionDiagnostics.recordVerification(transaction, ownerId: userId,
                                                       outcome: response.entitlement?.isPremium == true ? "active" : "inactive")
            SubscriptionDiagnostics.log(
                "backend_verify_succeeded",
                productId: transaction.productID,
                httpStatus: 200,
                entitlementActive: response.entitlement?.isPremium == true,
                correlationId: correlationId
            )
            if response.entitlement?.isPremium == true {
                NotificationCenter.default.post(
                    name: .subscriptionEntitlementDidUpdate,
                    object: response.entitlement,
                    userInfo: ["activationPending": false]
                )
            } else {
                // Server explicitly denied entitlement for a verified transaction.
                NotificationCenter.default.post(
                    name: .subscriptionEntitlementDidUpdate,
                    object: nil,
                    userInfo: ["rollback": true, "userId": userId]
                )
            }
            // Always finish after a successful backend verify to avoid retry loops
            // that leave Premium UI stuck on pending when entitlement flags lag.
            await transaction.finish()
            return response
        } catch {
            // Any failure (API, cancellation, transport) must free the id for a real retry.
            processedTransactionIds.remove(transaction.id)
            if let apiError = error as? APIError {
                let statusCode: Int
                switch apiError {
                case .server(let code), .serverWithDetail(let code, _):
                    statusCode = code
                default:
                    statusCode = 0
                }
                SubscriptionDiagnostics.recordVerification(transaction, ownerId: userId, outcome: "http_\(statusCode)")
                SubscriptionDiagnostics.log(
                    "backend_verify_failed",
                    productId: transaction.productID,
                    httpStatus: statusCode == 0 ? nil : statusCode,
                    correlationId: correlationId
                )
            } else {
                SubscriptionDiagnostics.recordVerification(transaction, ownerId: userId, outcome: "transport_error")
                SubscriptionDiagnostics.log(
                    "backend_verify_failed",
                    productId: transaction.productID,
                    correlationId: correlationId
                )
            }
            throw error
        }
    }

    private func listenForTransactionUpdates() async {
        for await update in Transaction.updates {
            switch update {
            case .verified(let transaction):
                guard StoreProductIDs.all.contains(transaction.productID) else {
                    await transaction.finish()
                    continue
                }
                guard let auth = APIClient.getAuthState() else { continue }
                SubscriptionDiagnostics.log(
                    "transaction_verified",
                    productId: transaction.productID
                )
                do {
                    _ = try await processVerifiedTransaction(
                        update,
                        transaction: transaction,
                        userId: auth.userId,
                        accessToken: auth.accessToken,
                        correlationId: "listener"
                    )
                } catch {
                    if let apiError = error as? APIError {
                        lastError = userFacingMessage(for: apiError)
                    } else {
                        lastError = error.localizedDescription
                    }
                }
            case .unverified(_, let error):
                SubscriptionDiagnostics.log(
                    "transaction_unverified",
                    errorDomain: (error as NSError).domain,
                    errorCode: (error as NSError).code
                )
            }
        }
    }

    private func signedTransactionString(from verification: VerificationResult<Transaction>) throws -> String {
        switch verification {
        case .verified:
            // StoreKit 2 exposes the Apple-signed JWS on VerificationResult.
            // Never fall back to a synthetic alg=none payload — production live
            // verifiers reject it and Premium stays off after a successful purchase.
            let jws = verification.jwsRepresentation.trimmingCharacters(in: .whitespacesAndNewlines)
            if jws.isEmpty || jws.split(separator: ".").count != 3 {
                #if DEBUG
                if UITestBootstrap.isMockAPIEnabled {
                    SubscriptionDiagnostics.log("jws_representation_uitest_stub")
                    return "eyJ0eXQiOiJKV1QifQ.eyJ1aXRlc3QiOiJzdHViIn0.stub"
                }
                #endif
                if jws.isEmpty {
                    SubscriptionDiagnostics.log("jws_representation_missing")
                    throw SubscriptionServiceError.verificationFailed
                }
                SubscriptionDiagnostics.log("jws_representation_malformed")
                throw SubscriptionServiceError.verificationFailed
            }
            return jws
        case .unverified(_, let error):
            throw error
        }
    }

    func userFacingMessage(for error: APIError, language: String? = nil) -> String {
        let lang = language ?? Self.uiLanguage
        switch error {
        case .serverWithDetail(_, let detail):
            let trimmed = detail.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed == "Purchase is already linked to another account." {
                return HiAirL10n.t("paywall.purchase_other_account", lang: lang)
            }
            if !trimmed.isEmpty {
                return trimmed
            }
            return HiAirL10n.t("paywall.server_error", lang: lang)
        case .server:
            return HiAirL10n.t("paywall.server_error", lang: lang)
        case .invalidURL, .invalidResponse:
            return HiAirL10n.t("paywall.network_error", lang: lang)
        }
    }

    private func purchaseConfirmed(
        _ product: Product,
        userId: String,
        performPurchase: StoreKitPurchase?
    ) async throws -> Product.PurchaseResult {
        isSystemPurchaseSheetActive = true
        defer { isSystemPurchaseSheetActive = false }
        let options = Self.purchaseOptions(for: userId)
        if let performPurchase {
            SubscriptionDiagnostics.log("purchase_via_swiftui_action", productId: product.id)
            return try await performPurchase(product, options)
        }
        // Fallback for non-SwiftUI callers. iPadOS 18.2+/26 needs a UI anchor;
        // scene-less purchase(options:) throws "Could not find a visible window".
        if #available(iOS 18.2, *) {
            if let viewController = Self.topViewController() {
                SubscriptionDiagnostics.log("purchase_via_view_controller", productId: product.id)
                return try await product.purchase(confirmIn: viewController, options: options)
            }
        }
        if #available(iOS 17.0, *) {
            if let scene = await Self.resolvePurchaseWindowScene() {
                SubscriptionDiagnostics.log("purchase_via_window_scene", productId: product.id)
                return try await product.purchase(confirmIn: scene, options: options)
            }
            SubscriptionDiagnostics.log("purchase_scene_unavailable", productId: product.id)
            throw SubscriptionServiceError.purchaseSceneUnavailable
        }
        return try await product.purchase(options: options)
    }

    static func fallbackStoreKitPurchase(
        _ product: Product,
        options: Set<Product.PurchaseOption>
    ) async throws -> Product.PurchaseResult {
        if #available(iOS 18.2, *) {
            if let viewController = topViewController() {
                SubscriptionDiagnostics.log("purchase_fallback_view_controller", productId: product.id)
                return try await product.purchase(confirmIn: viewController, options: options)
            }
        }
        if #available(iOS 17.0, *) {
            if let scene = await resolvePurchaseWindowScene() {
                SubscriptionDiagnostics.log("purchase_fallback_window_scene", productId: product.id)
                return try await product.purchase(confirmIn: scene, options: options)
            }
        }
        SubscriptionDiagnostics.log("purchase_fallback_sceneless", productId: product.id)
        return try await product.purchase(options: options)
    }

    @available(iOS 17.0, *)
    private static func resolvePurchaseWindowScene() async -> UIWindowScene? {
        for attempt in 0..<8 {
            if let scene = activeWindowScene() {
                return scene
            }
            if attempt < 7 {
                try? await Task.sleep(nanoseconds: 50_000_000)
            }
        }
        return activeWindowScene()
    }

    private static func activeWindowScene() -> UIWindowScene? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        if let active = scenes.first(where: { $0.activationState == .foregroundActive }) {
            return active
        }
        if let keyScene = scenes.flatMap(\.windows).first(where: \.isKeyWindow)?.windowScene {
            return keyScene
        }
        return scenes.first
    }

    private static func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let window =
            scenes.flatMap(\.windows).first(where: \.isKeyWindow)
            ?? scenes.flatMap(\.windows).first { !$0.isHidden }
        var controller = window?.rootViewController
        while let presented = controller?.presentedViewController {
            controller = presented
        }
        return controller
    }

    nonisolated static func purchaseOptions(for userId: String) -> Set<Product.PurchaseOption> {
        var options = Set<Product.PurchaseOption>()
        if let token = appAccountToken(from: userId) {
            options.insert(.appAccountToken(token))
        }
        return options
    }

    nonisolated static func appAccountToken(from userId: String) -> UUID? {
        if let uuid = UUID(uuidString: userId) {
            return uuid
        }
        let digest = SHA256.hash(data: Data(userId.utf8))
        let bytes = Array(digest.prefix(16))
        guard bytes.count == 16 else { return nil }
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3],
            bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11],
            bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }

    /// 4xx (except timeout/rate-limit) → permanent reject; do not keep optimistic Premium.
    static func isTerminalSubscriptionRejection(_ error: APIError) -> Bool {
        switch error {
        case .server(let code), .serverWithDetail(let code, _):
            return (400..<500).contains(code) && code != 408 && code != 429
        case .invalidURL, .invalidResponse:
            return false
        }
    }
}

enum SubscriptionServiceError: LocalizedError {
    case cancelled
    case pending
    case unknown
    case purchaseInProgress
    case verificationFailed
    case purchaseSceneUnavailable
    case restoreStoreUnavailable
    case restoreAppleSignInCancelled
    case restoreAppleSignInTimedOut
    case restoreAppleSignInFailed

    var errorDescription: String? {
        let lang = UserDefaults.standard.string(forKey: "session.preferredLanguage") ?? "ru"
        switch self {
        case .cancelled:
            return HiAirL10n.t("paywall.purchase_cancelled", lang: lang)
        case .pending:
            return HiAirL10n.t("paywall.purchase_pending", lang: lang)
        case .unknown, .purchaseSceneUnavailable:
            return HiAirL10n.t("paywall.generic_error", lang: lang)
        case .purchaseInProgress:
            return HiAirL10n.t("paywall.purchase_in_progress", lang: lang)
        case .restoreStoreUnavailable:
            return HiAirL10n.t("paywall.restore_store_unavailable", lang: lang)
        case .restoreAppleSignInCancelled:
            return HiAirL10n.t("paywall.restore_apple_cancelled", lang: lang)
        case .restoreAppleSignInTimedOut:
            return HiAirL10n.t("paywall.restore_apple_timeout", lang: lang)
        case .restoreAppleSignInFailed:
            return HiAirL10n.t("paywall.restore_apple_failed", lang: lang)
        case .verificationFailed:
            return HiAirL10n.t("paywall.verification_failed", lang: lang)
        }
    }
}

/// Side channel for JWS already emitted by a StoreKit sequence that may never finish.
final class RestoreEntitlementYields: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String] = []

    func yield(_ value: String) {
        lock.lock()
        values.append(value)
        lock.unlock()
    }

    func snapshot() -> [String] {
        lock.lock()
        defer { lock.unlock() }
        return values
    }

    func reset() {
        lock.lock()
        values = []
        lock.unlock()
    }
}
