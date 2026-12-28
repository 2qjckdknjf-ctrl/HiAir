import Foundation

/// Locale-aware date/time formatting for UI. Never surface raw ISO-8601 to users.
enum HiAirHumanDate {
    enum Style {
        case date
        case time
        case dateTime
        case dateMedium
    }

    private static let isoFractional: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let isoBasic: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    static func date(fromISO iso: String) -> Date? {
        let trimmed = iso.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if let date = isoFractional.date(from: trimmed) { return date }
        if let date = isoBasic.date(from: trimmed) { return date }
        // Fallback for "yyyy-MM-dd'T'HH:mm:ssZ" without fractional seconds variants.
        let legacy = DateFormatter()
        legacy.locale = Locale(identifier: "en_US_POSIX")
        legacy.timeZone = TimeZone(secondsFromGMT: 0)
        legacy.dateFormat = "yyyy-MM-dd'T'HH:mm:ssXXXXX"
        if let date = legacy.date(from: trimmed) { return date }
        legacy.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return legacy.date(from: trimmed)
    }

    static func string(
        from date: Date,
        locale: Locale = .autoupdatingCurrent,
        style: Style = .dateTime,
        timeZone: TimeZone = .autoupdatingCurrent
    ) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        switch style {
        case .date:
            formatter.dateStyle = .short
            formatter.timeStyle = .none
        case .time:
            formatter.dateStyle = .none
            formatter.timeStyle = .short
        case .dateTime:
            formatter.dateStyle = .short
            formatter.timeStyle = .short
        case .dateMedium:
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
        }
        return formatter.string(from: date)
    }

    /// Formats an ISO string for display. Returns `nil` if parsing fails (caller may hide or keep fallback).
    static func string(
        fromISO iso: String,
        locale: Locale = .autoupdatingCurrent,
        style: Style = .dateTime,
        timeZone: TimeZone = .autoupdatingCurrent
    ) -> String? {
        guard let date = date(fromISO: iso) else { return nil }
        return string(from: date, locale: locale, style: style, timeZone: timeZone)
    }

    /// Prefer human string; if ISO cannot be parsed, return a sanitized non-ISO fallback (never the raw ISO).
    static func display(
        fromISO iso: String,
        locale: Locale = .autoupdatingCurrent,
        style: Style = .dateTime,
        unavailable: String = "—"
    ) -> String {
        string(fromISO: iso, locale: locale, style: style) ?? unavailable
    }

    /// Compact range for planner windows, e.g. "08:00–09:00".
    static func timeRange(
        from start: Date,
        to end: Date,
        locale: Locale = .autoupdatingCurrent,
        timeZone: TimeZone = .autoupdatingCurrent
    ) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return "\(formatter.string(from: start))–\(formatter.string(from: end))"
    }

    static func timeRange(
        fromISO startISO: String,
        toISO endISO: String,
        locale: Locale = .autoupdatingCurrent,
        timeZone: TimeZone = .autoupdatingCurrent,
        unavailable: String = "—"
    ) -> String {
        guard let start = date(fromISO: startISO), let end = date(fromISO: endISO) else {
            return unavailable
        }
        return timeRange(from: start, to: end, locale: locale, timeZone: timeZone)
    }

    static func timeZone(identifier: String?) -> TimeZone {
        if let identifier, let zone = TimeZone(identifier: identifier) {
            return zone
        }
        return .autoupdatingCurrent
    }
}

/// Honest freshness and missing-metric captions.
/// Unknown or sample tokens are never rewritten as live.
enum HiAirFreshnessDisplay {
    static func normalized(_ raw: String?) -> String {
        raw?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() ?? ""
    }

    static func plannerCaptionKey(for freshness: String?) -> String? {
        switch normalized(freshness) {
        case "live":
            return "planner.freshness.live"
        case "cached":
            return "planner.freshness.cached"
        case "stale":
            return "planner.freshness.stale"
        case "sample", "estimated", "forecast", "derived":
            return "dashboard.source_estimated"
        case "":
            return nil
        default:
            return "dashboard.metric.unavailable"
        }
    }

    static func plannerCaption(for freshness: String?, lang: String) -> String {
        guard let key = plannerCaptionKey(for: freshness) else { return "" }
        return HiAirL10n.t(key, lang: lang)
    }

    /// Source provenance only. Forecast/derived are not missing metrics and never live.
    static func dashboardSourceKey(for source: String?) -> String {
        switch normalized(source) {
        case "live":
            return "dashboard.source_live"
        case "cached":
            return "dashboard.source_cached"
        case "sample", "estimated", "forecast", "derived", "mock", "observed", "stale", "":
            return "dashboard.source_estimated"
        default:
            return "dashboard.source_estimated"
        }
    }

    /// Freshness/staleness only. Source provenance must not reuse this mapper.
    static func dashboardFreshnessKey(for freshness: String?) -> String? {
        switch normalized(freshness) {
        case "live":
            return "dashboard.source_live"
        case "cached":
            return "dashboard.source_cached"
        case "stale":
            return "dashboard.freshness_stale"
        case "sample", "estimated", "forecast", "derived":
            return "dashboard.source_estimated"
        case "":
            return nil
        default:
            return "dashboard.metric.unavailable"
        }
    }

    static func isLive(_ freshness: String?) -> Bool {
        normalized(freshness) == "live"
    }

    static func weatherIconName(uv: Double?) -> String {
        guard let uv else { return "cloud.sun.fill" }
        return uv >= 5 ? "sun.max.fill" : "cloud.sun.fill"
    }
}
