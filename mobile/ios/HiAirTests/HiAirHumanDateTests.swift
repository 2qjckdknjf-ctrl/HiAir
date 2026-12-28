import XCTest
@testable import HiAir

final class HiAirHumanDateTests: XCTestCase {
    func testParsesISOInternetDateTime() {
        let date = HiAirHumanDate.date(fromISO: "2024-07-19T08:00:00+00:00")
        XCTAssertNotNil(date)
    }

    func testParsesISOWithFractionalSeconds() {
        let date = HiAirHumanDate.date(fromISO: "2026-07-18T07:16:06.013733+00:00")
        XCTAssertNotNil(date)
    }

    func testDisplayNeverReturnsRawISO() {
        let iso = "2024-07-19T08:00:00+00:00"
        let displayed = HiAirHumanDate.display(
            fromISO: iso,
            locale: Locale(identifier: "en_US"),
            style: .dateTime,
            unavailable: "—"
        )
        XCTAssertFalse(displayed.contains("T08:00:00"))
        XCTAssertFalse(displayed.contains("+00:00"))
        XCTAssertNotEqual(displayed, iso)
    }

    func testInvalidISOReturnsUnavailableFallback() {
        let displayed = HiAirHumanDate.display(fromISO: "not-a-date", unavailable: "—")
        XCTAssertEqual(displayed, "—")
    }

    func testTimeRangeUsesEnDash() {
        let start = HiAirHumanDate.date(fromISO: "2024-07-19T08:00:00Z")!
        let end = HiAirHumanDate.date(fromISO: "2024-07-19T09:00:00Z")!
        let range = HiAirHumanDate.timeRange(
            from: start,
            to: end,
            locale: Locale(identifier: "en_GB"),
            timeZone: TimeZone(secondsFromGMT: 0)!
        )
        XCTAssertTrue(range.contains("–"))
        XCTAssertFalse(range.contains("T08"))
    }
}

final class HiAirFreshnessDisplayTests: XCTestCase {
    func testKnownFreshnessTokensStayHonest() {
        XCTAssertEqual(HiAirFreshnessDisplay.plannerCaptionKey(for: "live"), "planner.freshness.live")
        XCTAssertEqual(HiAirFreshnessDisplay.plannerCaptionKey(for: "cached"), "planner.freshness.cached")
        XCTAssertEqual(HiAirFreshnessDisplay.plannerCaption(for: "live", lang: "en"), "Forecast updated")
        XCTAssertTrue(HiAirFreshnessDisplay.isLive("live"))
        XCTAssertEqual(HiAirFreshnessDisplay.weatherIconName(uv: 6), "sun.max.fill")
        XCTAssertEqual(HiAirFreshnessDisplay.weatherIconName(uv: 2), "cloud.sun.fill")
    }

    func testSampleUnknownAndMissingUvAreNeverTreatedAsLiveOrZero() {
        for token in ["sample", "estimated", "mock", "unknown", "openmeteo"] {
            let caption = HiAirFreshnessDisplay.plannerCaption(for: token, lang: "en")
            XCTAssertNotEqual(caption, "Forecast updated")
            XCTAssertFalse(caption.localizedCaseInsensitiveContains("Live"))
            XCTAssertFalse(HiAirFreshnessDisplay.isLive(token))
        }
        XCTAssertEqual(HiAirFreshnessDisplay.plannerCaption(for: "sample", lang: "en"), "Estimated from nearby data")
        XCTAssertEqual(HiAirFreshnessDisplay.plannerCaption(for: "unknown", lang: "en"), "Unavailable")
        XCTAssertEqual(HiAirFreshnessDisplay.plannerCaption(for: nil, lang: "en"), "")
        XCTAssertEqual(HiAirFreshnessDisplay.dashboardSourceKey(for: "sample"), "dashboard.source_estimated")
        XCTAssertEqual(HiAirFreshnessDisplay.dashboardSourceKey(for: "mystery"), "dashboard.source_estimated")
        XCTAssertNotEqual(HiAirFreshnessDisplay.dashboardSourceKey(for: "mystery"), "dashboard.source_live")
        XCTAssertEqual(HiAirFreshnessDisplay.weatherIconName(uv: nil), "cloud.sun.fill")
        XCTAssertNotEqual(HiAirFreshnessDisplay.weatherIconName(uv: nil), HiAirFreshnessDisplay.weatherIconName(uv: 6))
    }

    func testForecastDerivedSourcesStayDistinctFromFreshnessAndMissingMetrics() {
        for source in ["forecast", "derived"] {
            let key = HiAirFreshnessDisplay.dashboardSourceKey(for: source)
            XCTAssertEqual(key, "dashboard.source_estimated")
            XCTAssertNotEqual(key, "dashboard.metric.unavailable")
            XCTAssertNotEqual(key, "dashboard.source_live")
            XCTAssertNotEqual(key, "dashboard.freshness_stale")
            XCTAssertFalse(HiAirFreshnessDisplay.isLive(source))
            XCTAssertNotEqual(HiAirFreshnessDisplay.plannerCaption(for: source, lang: "en"), "Forecast updated")
        }
        XCTAssertEqual(HiAirFreshnessDisplay.dashboardSourceKey(for: "live"), "dashboard.source_live")
        XCTAssertEqual(HiAirFreshnessDisplay.dashboardSourceKey(for: "cached"), "dashboard.source_cached")
        XCTAssertEqual(HiAirFreshnessDisplay.dashboardSourceKey(for: "stale"), "dashboard.source_estimated")
        XCTAssertNotEqual(HiAirFreshnessDisplay.dashboardSourceKey(for: "stale"), "dashboard.freshness_stale")
        XCTAssertEqual(HiAirFreshnessDisplay.dashboardFreshnessKey(for: "stale"), "dashboard.freshness_stale")
        XCTAssertEqual(HiAirFreshnessDisplay.dashboardFreshnessKey(for: "forecast"), "dashboard.source_estimated")
        XCTAssertNotEqual(HiAirFreshnessDisplay.dashboardFreshnessKey(for: "forecast"), "dashboard.metric.unavailable")
        XCTAssertNil(HiAirFreshnessDisplay.dashboardFreshnessKey(for: nil))
        XCTAssertNil(HiAirFreshnessDisplay.dashboardFreshnessKey(for: ""))
        XCTAssertEqual(HiAirFreshnessDisplay.weatherIconName(uv: nil), "cloud.sun.fill")
    }
}

final class HiAirStatusLevelTests: XCTestCase {
    func testMapsLegacyRiskTokens() {
        XCTAssertEqual(HiAirStatusLevel(riskLevel: "low"), .good)
        XCTAssertEqual(HiAirStatusLevel(riskLevel: "moderate"), .moderate)
        XCTAssertEqual(HiAirStatusLevel(riskLevel: "high"), .bad)
        XCTAssertEqual(HiAirStatusLevel(riskLevel: "excellent"), .excellent)
    }
}
