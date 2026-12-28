package com.hiair.ui.design

import com.hiair.ui.i18n.AndroidL10n

/**
 * Honest freshness and missing-metric captions.
 * Unknown or sample tokens are never rewritten as live.
 */
object HiAirFreshnessDisplay {
    fun normalized(raw: String?): String = raw?.trim()?.lowercase().orEmpty()

    fun plannerCaptionKey(freshness: String?): String? {
        return when (normalized(freshness)) {
            "live" -> "planner.freshness.live"
            "cached" -> "planner.freshness.cached"
            "stale" -> "planner.freshness.stale"
            "sample", "estimated", "forecast", "derived" -> "dashboard.source_estimated"
            "" -> null
            else -> "dashboard.metric.unavailable"
        }
    }

    fun plannerCaption(freshness: String?, preferredLanguage: String): String {
        val key = plannerCaptionKey(freshness) ?: return ""
        return AndroidL10n.t(key, preferredLanguage)
    }

    fun dashboardLabelKey(freshness: String?): String? {
        return when (normalized(freshness)) {
            "live" -> "planner.freshness.live"
            "cached" -> "planner.freshness.cached"
            "stale" -> "planner.freshness.stale"
            "sample", "estimated", "forecast", "derived" -> "dashboard.source_estimated"
            "" -> null
            else -> "dashboard.metric.unavailable"
        }
    }

    /** Source provenance only. Forecast/derived are not missing metrics and never live. */
    fun dashboardSourceKey(source: String?): String {
        return when (normalized(source)) {
            "live" -> "dashboard.source_live"
            "cached" -> "dashboard.source_cached"
            else -> "dashboard.source_estimated"
        }
    }

    fun isLive(freshness: String?): Boolean = normalized(freshness) == "live"

    fun metricCaption(value: String?, unavailableLabel: String): String {
        return value?.takeIf { it.isNotBlank() } ?: unavailableLabel
    }
}
