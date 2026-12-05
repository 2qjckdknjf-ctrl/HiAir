import Charts
import SwiftUI

@MainActor
final class InsightsViewModel: ObservableObject {
    static let targetLogDays = 7

    enum InsightSource: String, CaseIterable, Hashable {
        case history
        case bundle
        case patterns
        case adaptation
    }

    @Published var loading = false
    @Published var statusText = ""
    @Published var items: [PersonalPatternInsight] = []
    @Published var trends: [HealthInsightCardDTO] = []
    @Published var associations: [HealthInsightCardDTO] = []
    @Published var insufficient: [InsufficientDataCardDTO] = []
    @Published var todaySummary: String = ""
    @Published var healthStatusText: String = ""
    @Published var lastError: String? = nil
    @Published var partialFailure = false
    @Published var failedSources: Set<InsightSource> = []
    @Published var loggedDays = 0
    @Published var generatedAtDisplay = ""
    @Published var premiumLocked = false
    @Published var adaptation: PersonalAdaptationSnapshot?
    @Published var windowDays: Int = 30

    private let apiClient: APIClient
    private var refreshGeneration = 0
    private var refreshOwner = ""
    private let deadlineNanoseconds: UInt64

    init(apiClient: APIClient = .live(), deadlineNanoseconds: UInt64 = 10_000_000_000) {
        self.apiClient = apiClient
        self.deadlineNanoseconds = deadlineNanoseconds
    }

    var hasContent: Bool { !todaySummary.isEmpty || !items.isEmpty || !trends.isEmpty || !associations.isEmpty || !insufficient.isEmpty || adaptation != nil }

    // DTOs are immutable values transferred once from each request to the main actor.
    private enum FetchResult: @unchecked Sendable {
        case history(Result<SymptomHistoryResponse, Error>)
        case bundle(Result<HealthInsightsBundleDTO, Error>)
        case patterns(Result<PersonalPatternsResponse, Error>)
        case adaptation(Result<PersonalAdaptationSnapshot, Error>)
        case deadline
    }

    private nonisolated static func capture<T>(_ operation: () async throws -> T) async -> Result<T, Error> {
        do { return .success(try await operation()) } catch { return .failure(error) }
    }

    var progressFraction: Double {
        Double(min(loggedDays, Self.targetLogDays)) / Double(Self.targetLogDays)
    }

    func refresh(
        profileId: String,
        userId: String,
        accessToken: String,
        language: String,
        windowDays: Int? = nil,
        sources: Set<InsightSource>? = nil,
        onPremiumRequired: (() -> Void)? = nil
    ) async {
        let previousWindow = self.windowDays
        let days = windowDays ?? previousWindow
        let windowChanged = days != previousWindow
        self.windowDays = days
        refreshGeneration += 1
        let generation = refreshGeneration
        let owner = userId + ":" + profileId + ":" + String(days) + ":" + language
        if refreshOwner != owner || windowChanged {
            items = []; trends = []; associations = []; insufficient = []
            todaySummary = ""; healthStatusText = ""; loggedDays = 0; adaptation = nil; generatedAtDisplay = ""
            failedSources = []
        }
        refreshOwner = owner
        let targets: Set<InsightSource> = {
            if let sources, !sources.isEmpty { return sources }
            if !failedSources.isEmpty, !windowChanged { return failedSources }
            return Set(InsightSource.allCases)
        }()
        loading = true
        lastError = nil
        partialFailure = false
        premiumLocked = false
        let started = Date()
        var completed = 0
        var nextFailed = failedSources.subtracting(targets)
        var finishedSources = Set<InsightSource>()
        let expectedCount = targets.count
        let client = apiClient
        let deadline = deadlineNanoseconds
        defer {
            if generation == refreshGeneration {
                loading = false
                // Timed-out targets that never finished count as failed.
                nextFailed.formUnion(targets.subtracting(finishedSources))
                failedSources = nextFailed
                let hadFailure = !nextFailed.isEmpty
                partialFailure = hadFailure
                if hadFailure {
                    statusText = hasContent
                        ? HiAirL10n.t("insights.partial_body", lang: language)
                        : HiAirL10n.t("insights.failed", lang: language)
                    if !hasContent { lastError = statusText }
                } else {
                    let total = trends.count + associations.count + items.count
                    statusText = total == 0 ? HiAirL10n.t("state.empty.insights.body", lang: language)
                        : "\(total) \(HiAirL10n.t("insights.count", lang: language))"
                }
                ProductAnalytics.track("insights_load_finished", properties: [
                    "duration_ms": String(Int(Date().timeIntervalSince(started) * 1000)),
                    "result": hadFailure ? "partial_or_failed" : "success",
                    "sources": targets.map(\.rawValue).sorted().joined(separator: ",")
                ])
            }
        }
        func recordFailure(_ source: InsightSource, _ error: Error) {
            finishedSources.insert(source)
            if error is CancellationError { return }
            if let api = error as? APIError {
                switch api {
                case .server(402), .serverWithDetail(402, _):
                    premiumLocked = true
                    onPremiumRequired?()
                    return // A normal entitlement boundary is not a transport failure.
                default: break
                }
            }
            nextFailed.insert(source)
        }
        await withTaskGroup(of: FetchResult.self) { group in
            if targets.contains(.history) {
                group.addTask { .history(await Self.capture {
                    try await client.fetchSymptomHistory(profileId: profileId, userId: userId, accessToken: accessToken)
                }) }
            }
            if targets.contains(.bundle) {
                group.addTask { .bundle(await Self.capture {
                    try await client.fetchHealthInsightsBundle(profileId: profileId, userId: userId,
                        accessToken: accessToken, windowDays: days, language: language)
                }) }
            }
            if targets.contains(.patterns) {
                group.addTask { .patterns(await Self.capture {
                    try await client.fetchPersonalPatterns(profileId: profileId, userId: userId,
                        accessToken: accessToken, windowDays: days, language: language)
                }) }
            }
            if targets.contains(.adaptation) {
                group.addTask { .adaptation(await Self.capture {
                    try await client.fetchAdaptation(profileId: profileId, userId: userId, accessToken: accessToken)
                }) }
            }
            group.addTask {
                try? await Task.sleep(nanoseconds: deadline)
                return .deadline
            }
            for await result in group {
                guard generation == refreshGeneration, !Task.isCancelled else { group.cancelAll(); break }
                if case .deadline = result {
                    group.cancelAll()
                    break
                }
                completed += 1
                switch result {
                case .history(.success(let history)):
                    finishedSources.insert(.history)
                    nextFailed.remove(.history)
                    loggedDays = uniqueLogDays(from: history.items)
                case .bundle(.success(let bundle)):
                    finishedSources.insert(.bundle)
                    nextFailed.remove(.bundle)
                    trends = bundle.trends; associations = bundle.associations; insufficient = bundle.insufficientData
                    if loggedDays == 0, let have = bundle.insufficientData.first?.have { loggedDays = have }
                    generatedAtDisplay = HiAirHumanDate.display(fromISO: bundle.generatedAt,
                        locale: Locale(identifier: language), style: .dateTime)
                    todaySummary = formatToday(bundle.today, language: language)
                    if let status = bundle.healthDataStatus {
                        let syncKey: String
                        switch (status.syncStatus ?? "").lowercased() {
                        case "ok", "success", "synced": syncKey = "insights.sync.ok"
                        case "partial": syncKey = "insights.sync.partial"
                        case "pending", "syncing": syncKey = "insights.sync.pending"
                        case "error", "failed": syncKey = "insights.sync.error"
                        default: syncKey = "insights.sync.unknown"
                        }
                        healthStatusText = String(format: HiAirL10n.t("insights.health_status", lang: language),
                            locale: Locale(identifier: language), status.metricDays ?? 0,
                            HiAirL10n.t(syncKey, lang: language))
                    } else { healthStatusText = HiAirL10n.t("insights.health_status_unknown", lang: language) }
                    ProductAnalytics.track("insights_primary_loaded", properties: [
                        "duration_ms": String(Int(Date().timeIntervalSince(started) * 1000))
                    ])
                    loading = false // Primary cards do not wait for optional legacy/adaptation requests.
                case .patterns(.success(let patterns)):
                    finishedSources.insert(.patterns)
                    nextFailed.remove(.patterns)
                    items = patterns.items
                case .adaptation(.success(let value)):
                    finishedSources.insert(.adaptation)
                    nextFailed.remove(.adaptation)
                    adaptation = value
                case .history(.failure(let error)): recordFailure(.history, error)
                case .bundle(.failure(let error)): recordFailure(.bundle, error)
                case .patterns(.failure(let error)): recordFailure(.patterns, error)
                case .adaptation(.failure(let error)): recordFailure(.adaptation, error)
                case .deadline: break
                }
                if completed == expectedCount { group.cancelAll(); break }
            }
        }
    }

    private func uniqueLogDays(from items: [SymptomHistoryItem]) -> Int {
        let calendar = Calendar.current
        var days = Set<DateComponents>()
        for item in items {
            guard let date = HiAirHumanDate.date(fromISO: item.loggedAt) else { continue }
            days.insert(calendar.dateComponents([.year, .month, .day], from: date))
        }
        return days.count
    }

    private func formatToday(_ today: [String: AnyCodableValue]?, language: String) -> String {
        guard let today else { return HiAirL10n.t("insights.today.empty", lang: language) }
        var parts: [String] = []
        if let steps = intValue(today["steps"]) {
            parts.append(String(format: HiAirL10n.t("insights.today.steps", lang: language), steps))
        }
        if let sleep = intValue(today["sleepMinutes"]) {
            parts.append(String(format: HiAirL10n.t("insights.today.sleep", lang: language), sleep))
        }
        if let rhr = intValue(today["restingHeartRate"]) {
            parts.append(String(format: HiAirL10n.t("insights.today.rhr", lang: language), rhr))
        }
        if let hrv = intValue(today["hrv"]) {
            parts.append(String(format: HiAirL10n.t("insights.today.hrv", lang: language), hrv))
        }
        if let spo2 = intValue(today["oxygenSaturation"] ?? today["spo2"]) {
            parts.append(String(format: HiAirL10n.t("insights.today.spo2", lang: language), spo2))
        }
        if let resp = intValue(today["respiratoryRate"]) {
            parts.append(String(format: HiAirL10n.t("insights.today.resp", lang: language), resp))
        }
        if let distance = intValue(today["distanceMeters"]) {
            let km = Double(distance) / 1000.0
            parts.append(String(format: HiAirL10n.t("insights.today.distance", lang: language), km))
        }
        if let energy = intValue(today["activeEnergyKcal"]) {
            parts.append(String(format: HiAirL10n.t("insights.today.energy", lang: language), energy))
        }
        if let vo2 = intValue(today["vo2Max"]) {
            parts.append(String(format: HiAirL10n.t("insights.today.vo2", lang: language), vo2))
        }
        if let workouts = intValue(today["workoutCount"]), workouts > 0 {
            parts.append(String(format: HiAirL10n.t("insights.today.workouts", lang: language), workouts))
        }
        return parts.isEmpty ? HiAirL10n.t("insights.today.empty", lang: language) : parts.joined(separator: " · ")
    }

    private func intValue(_ value: AnyCodableValue?) -> Int? {
        switch value {
        case .int(let v): return v
        case .double(let v): return Int(v.rounded())
        default: return nil
        }
    }
}

struct InsightsView: View {
    @EnvironmentObject var session: AppSession
    @StateObject private var viewModel = InsightsViewModel()

    var body: some View {
        HiAirAdaptiveLayout { width, mode in
            ScrollView {
                VStack(alignment: .leading, spacing: HiAirResponsiveSpacing.sectionSpacing(for: mode)) {
                    Text(session.l("tab.insights"))
                        .font(AuroraTokens.Typography.displayLG)
                        .foregroundStyle(HiAirV2Theme.primaryText)
                        .accessibilityAddTraits(.isHeader)

                    if session.profileId.isEmpty {
                        ProfileBootstrapCard(
                            titleKey: "planner.empty.no_profile.title",
                            bodyKey: "planner.empty.no_profile.body",
                            ctaKey: "planner.empty.no_profile.cta",
                            ctaAccessibilityID: HiAirAccessibilityID.Insights.createProfileCTA,
                            onReady: { await refreshInsights() }
                        )
                    } else if viewModel.loading && !viewModel.hasContent {
                        HiAirLoadingView(message: session.l("insights.loading"))
                            .v2Card()
                    } else if let lastError = viewModel.lastError {
                        HiAirErrorView(
                            title: session.l("common.error.title"),
                            message: lastError,
                            retryTitle: session.l("insights.retry"),
                            onRetry: { Task { await refreshInsights() } }
                        )
                        .v2Card()
                    } else {
                        if viewModel.partialFailure {
                            // Soft local banner — keep available content visible.
                            VStack(alignment: .leading, spacing: 8) {
                                Text(session.l("insights.partial_title"))
                                    .font(AuroraTokens.Typography.titleMD)
                                    .foregroundStyle(HiAirV2Theme.primaryText)
                                Text(session.l("insights.partial_body"))
                                    .font(AuroraTokens.Typography.bodyMD)
                                    .foregroundStyle(HiAirV2Theme.secondaryText)
                                Button(session.l("insights.retry")) {
                                    Task { await refreshFailedInsights() }
                                }
                                .buttonStyle(HiAirSecondaryButtonStyle())
                            }
                            .v2Card()
                        }
                        windowPicker
                        todayCard
                        adaptationCard
                        if viewModel.premiumLocked {
                            premiumLockedCard
                        }
                        progressCard
                        trendsSection
                        associationsSection
                        insufficientSection
                        healthStatusCard
                        if !viewModel.items.isEmpty {
                            premiumPatternsSection
                        }
                        checklistCard
                    }

                    Button(viewModel.loading ? session.l("insights.loading") : session.l("insights.refresh")) {
                        Task {
                            if session.profileId.isEmpty {
                                // Explicit user refresh — do not reuse a prior terminal ensure failure.
                                session.beginExplicitProfileEnsureCycle()
                                _ = await session.ensureProfileIdIfNeeded()
                            }
                            guard !session.profileId.isEmpty else { return }
                            await refreshInsights()
                            session.markChecklistItem("recommendations", done: true)
                        }
                    }
                    .buttonStyle(HiAirGradientButtonStyle())
                    .disabled(viewModel.loading)
                    .accessibilityIdentifier(HiAirAccessibilityID.Insights.refresh)
                }
                .hiAirContentWidth(for: width)
                .hiAirScreenPadding(for: width)
                .hiAirMainTabScrollContent()
            }
        }
        .hiAirPageBackground()
        .task(id: session.userId + ":" + session.profileId) {
            if UITestBootstrap.disableAutoProfileBootstrap {
                return
            }
            if session.profileId.isEmpty {
                _ = await session.ensureProfileIdIfNeeded()
            }
            guard !session.profileId.isEmpty else { return }
            await refreshInsights()
            session.markChecklistItem("recommendations", done: true)
        }
    }

    private var windowPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            HiAirSectionHeader(title: session.l("insights.window.title"))
            HStack(spacing: 8) {
                windowChip(days: 7, title: session.l("insights.window.7d"))
                windowChip(days: 30, title: session.l("insights.window.30d"))
            }
            Text(session.l("insights.window.hint"))
                .font(HiAirTypography.caption)
                .foregroundStyle(HiAirColors.Text.tertiary)
        }
        .v2Card()
    }

    private func windowChip(days: Int, title: String) -> some View {
        let selected = viewModel.windowDays == days
        return Button {
            Task {
                await viewModel.refresh(
                    profileId: session.profileId,
                    userId: session.userId,
                    accessToken: session.accessToken,
                    language: session.preferredLanguage,
                    windowDays: days,
                    onPremiumRequired: { presentPaywallIfNeeded() }
                )
            }
        } label: {
            Text(title)
                .font(AuroraTokens.Typography.bodyMD)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(selected ? HiAirV2Theme.accentStart.opacity(0.22) : HiAirV2Theme.cardFill)
                .foregroundStyle(HiAirV2Theme.primaryText)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    private var todayCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(session.l("insights.section.today"))
                .font(AuroraTokens.Typography.titleMD)
                .foregroundStyle(HiAirV2Theme.primaryText)
            Text(viewModel.todaySummary.isEmpty ? session.l("insights.today.empty") : viewModel.todaySummary)
                .accessibilityIdentifier(viewModel.todaySummary.isEmpty ? "insights.primary.unavailable" : "insights.primary.ready")
                .font(AuroraTokens.Typography.bodyMD)
                .foregroundStyle(HiAirV2Theme.secondaryText)
            if !viewModel.generatedAtDisplay.isEmpty {
                Text(viewModel.generatedAtDisplay)
                    .font(AuroraTokens.Typography.caption)
                    .foregroundStyle(HiAirV2Theme.tertiaryText)
            }
        }
        .v2Card()
    }

    @ViewBuilder
    private var adaptationCard: some View {
        if let snapshot = viewModel.adaptation {
            VStack(alignment: .leading, spacing: 10) {
                Text(session.l("insights.adaptation.title"))
                    .font(AuroraTokens.Typography.titleMD)
                    .foregroundStyle(HiAirV2Theme.primaryText)
                let availableBaselines = snapshot.baselines.filter(\.available)
                if availableBaselines.isEmpty {
                    Text(session.l("insights.adaptation.baselines.empty"))
                        .font(AuroraTokens.Typography.bodyMD)
                        .foregroundStyle(HiAirV2Theme.secondaryText)
                } else {
                    ForEach(availableBaselines) { baseline in
                        Text(adaptationBaselineLine(baseline))
                            .font(AuroraTokens.Typography.bodyMD)
                            .foregroundStyle(HiAirV2Theme.secondaryText)
                    }
                }
                if snapshot.protectedDays.available {
                    Text(adaptationProtectedDaysLine(snapshot.protectedDays))
                        .font(AuroraTokens.Typography.bodyMD)
                        .foregroundStyle(HiAirV2Theme.secondaryText)
                }
            }
            .v2Card()
        }
    }

    private func adaptationBaselineLine(_ baseline: PersonalBaseline) -> String {
        let metric = session.l("insights.adaptation.metric.\(baseline.metric)")
        let window = session.l("insights.adaptation.window.\(baseline.window)")
        guard let value = baseline.value else {
            return "\(metric) (\(window)): \(session.l("dashboard.hazards.unavailable"))"
        }
        return String(
            format: session.l("insights.adaptation.baseline_line"),
            locale: Locale(identifier: session.preferredLanguage),
            metric,
            window,
            value
        )
    }

    private func adaptationProtectedDaysLine(_ summary: ProtectedDaysSummary) -> String {
        String(
            format: session.l("insights.adaptation.protected_days"),
            locale: Locale(identifier: session.preferredLanguage),
            summary.highRiskPeriodsAvoided,
            summary.workoutsMoved,
            summary.ventilationWindowsUsed,
            summary.poorAirExposureReduced
        )
    }

    private var premiumLockedCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            if session.premiumActivationPending {
                Text(session.l("paywall.verify_pending_no_repurchase"))
                    .font(AuroraTokens.Typography.bodyMD)
                    .foregroundStyle(HiAirV2Theme.secondaryText)
                    .accessibilityIdentifier("insights.premium_pending")
            } else {
                Text(session.l("insights.premium_locked.title"))
                    .font(AuroraTokens.Typography.titleMD)
                    .foregroundStyle(HiAirV2Theme.primaryText)
                Text(session.l("insights.premium_locked.body"))
                    .font(AuroraTokens.Typography.bodyMD)
                    .foregroundStyle(HiAirV2Theme.secondaryText)
                Button(session.l("insights.premium_locked.cta")) {
                    presentPaywallIfNeeded()
                }
                .buttonStyle(HiAirGradientButtonStyle())
            }
        }
        .v2Card()
        .accessibilityIdentifier(session.premiumActivationPending ? "insights.premium_pending" : "insights.premium_locked")
    }

    private var trendsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(session.l("insights.section.trends"))
                .font(AuroraTokens.Typography.titleMD)
                .foregroundStyle(HiAirV2Theme.primaryText)
            if viewModel.trends.isEmpty {
                Text(session.l("insights.section.trends.empty"))
                    .font(AuroraTokens.Typography.bodyMD)
                    .foregroundStyle(HiAirV2Theme.secondaryText)
            } else {
                ForEach(viewModel.trends) { card in
                    insightCard(card)
                }
            }
        }
    }

    private var associationsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(session.l("insights.section.associations"))
                .font(AuroraTokens.Typography.titleMD)
                .foregroundStyle(HiAirV2Theme.primaryText)
            if viewModel.associations.isEmpty {
                Text(session.l("insights.section.associations.empty"))
                    .font(AuroraTokens.Typography.bodyMD)
                    .foregroundStyle(HiAirV2Theme.secondaryText)
            } else {
                ForEach(viewModel.associations) { card in
                    insightCard(card)
                }
            }
        }
    }

    private var insufficientSection: some View {
        Group {
            if !viewModel.insufficient.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text(session.l("insights.section.insufficient"))
                        .font(AuroraTokens.Typography.titleMD)
                        .foregroundStyle(HiAirV2Theme.primaryText)
                    ForEach(viewModel.insufficient) { card in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(card.message)
                                .font(AuroraTokens.Typography.bodyMD)
                                .foregroundStyle(HiAirV2Theme.secondaryText)
                            if let have = card.have, let need = card.need {
                                Text(String(format: session.l("insights.progress_days"), have, need))
                                    .font(AuroraTokens.Typography.caption)
                                    .foregroundStyle(HiAirV2Theme.tertiaryText)
                            }
                        }
                        .v2Card()
                    }
                }
            }
        }
    }

    private var healthStatusCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(session.l("insights.section.health_status"))
                .font(AuroraTokens.Typography.titleMD)
            Text(viewModel.healthStatusText)
                .font(AuroraTokens.Typography.bodyMD)
                .foregroundStyle(HiAirV2Theme.secondaryText)
        }
        .v2Card()
    }

    private var premiumPatternsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(session.l("insights.section.premium_patterns"))
                .font(AuroraTokens.Typography.titleMD)
            ForEach(Array(viewModel.items.enumerated()), id: \.offset) { _, item in
                VStack(alignment: .leading, spacing: 6) {
                    Text(item.humanReadableText)
                        .font(AuroraTokens.Typography.bodyMD)
                        .foregroundStyle(HiAirV2Theme.primaryText)
                }
                .v2Card()
            }
        }
    }

    private func insightCard(_ card: HealthInsightCardDTO) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(card.title)
                .font(HiAirTypography.titleMD)
                .foregroundStyle(HiAirColors.Text.primary)
            Text(card.observation)
                .font(HiAirTypography.bodyMD)
                .foregroundStyle(HiAirColors.Text.secondary)
            if let points = card.chart?.points, points.count >= 2 {
                Chart(points) { point in
                    LineMark(
                        x: .value("Day", point.date),
                        y: .value("Value", point.value)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(HiAirColors.Brand.orbCyan.gradient)
                    AreaMark(
                        x: .value("Day", point.date),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(HiAirColors.Brand.orbCyan.opacity(0.12))
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .frame(height: 72)
                .accessibilityHidden(true)
            }
            if let recommendation = card.recommendation, !recommendation.isEmpty {
                Text(recommendation)
                    .font(HiAirTypography.bodyMD)
                    .foregroundStyle(HiAirColors.Text.primary)
            }
            Text(confidenceLabel(card.confidence))
                .font(HiAirTypography.caption)
                .foregroundStyle(HiAirColors.Text.tertiary)
            if let why = card.whyShown {
                Text(why)
                    .font(HiAirTypography.caption)
                    .foregroundStyle(HiAirColors.Text.tertiary)
            }
            if let limitations = card.limitations {
                ForEach(limitations, id: \.self) { line in
                    Text(line)
                        .font(HiAirTypography.caption)
                        .foregroundStyle(HiAirColors.Text.tertiary)
                }
            }
        }
        .v2Card()
        .accessibilityElement(children: .combine)
    }

    private func confidenceLabel(_ value: String) -> String {
        switch value {
        case "preliminary": return session.l("insights.confidence.preliminary")
        case "moderate": return session.l("insights.confidence.moderate")
        case "stronger": return session.l("insights.confidence.stronger")
        case "insufficient": return session.l("insights.confidence.insufficient")
        default: return session.l("insights.confidence.preliminary")
        }
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: HiAirSpacing.md) {
            Text(session.l("insights.progress_title"))
                .font(AuroraTokens.Typography.titleMD)
                .foregroundStyle(HiAirV2Theme.primaryText)
            Text(
                String(
                    format: session.l("insights.progress_days"),
                    locale: Locale(identifier: session.preferredLanguage),
                    viewModel.loggedDays,
                    InsightsViewModel.targetLogDays
                )
            )
            .font(AuroraTokens.Typography.bodyMD)
            .foregroundStyle(HiAirV2Theme.primaryText)
            ProgressView(value: viewModel.progressFraction)
                .tint(HiAirV2Theme.accentStart)
            Text(viewModel.statusText)
                .font(AuroraTokens.Typography.caption)
                .foregroundStyle(HiAirV2Theme.secondaryText)
        }
        .v2Card()
    }

    private var checklistCard: some View {
        VStack(alignment: .leading, spacing: HiAirSpacing.sm) {
            Text(session.l("insights.next_step"))
                .font(AuroraTokens.Typography.titleMD)
                .foregroundStyle(HiAirV2Theme.primaryText)
            Button(session.l("insights.next.log_symptoms")) {
                session.selectedTab = 3
            }
            .buttonStyle(HiAirSecondaryButtonStyle())
            .frame(minHeight: 44)
            Button(session.l("insights.next.open_planner")) {
                session.selectedTab = 1
            }
            .buttonStyle(HiAirSecondaryButtonStyle())
            .frame(minHeight: 44)
        }
        .v2Card()
    }

    private func refreshInsights() async {
        await viewModel.refresh(
            profileId: session.profileId,
            userId: session.userId,
            accessToken: session.accessToken,
            language: session.preferredLanguage,
            onPremiumRequired: { presentPaywallIfNeeded() }
        )
    }

    /// Retry only sections that failed — keep already-loaded content.
    private func refreshFailedInsights() async {
        let failed = viewModel.failedSources
        await viewModel.refresh(
            profileId: session.profileId,
            userId: session.userId,
            accessToken: session.accessToken,
            language: session.preferredLanguage,
            sources: failed.isEmpty ? nil : failed,
            onPremiumRequired: { presentPaywallIfNeeded() }
        )
    }

    /// Pending Premium activation must not bounce the buyer back into the paywall.
    private func presentPaywallIfNeeded() {
        guard !session.premiumActivationPending else { return }
        session.showPaywall = true
    }
}
